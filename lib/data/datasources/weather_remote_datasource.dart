import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/core/utils/http_date_parser.dart';
import 'package:rain/core/utils/http_request.dart';
import 'package:rain/core/utils/location_label.dart';
import 'package:rain/data/datasources/air_quality_remote_datasource.dart';
import 'package:rain/data/datasources/json_isolate_parsers.dart';
import 'package:rain/data/mappers/air_quality_mapper.dart';
import 'package:rain/data/models/air_quality_api.dart';
import 'package:rain/data/models/city_api.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/data/models/weather_api.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/mappers/weather_mapper.dart';
import 'package:rain/core/weather/weather_cache_validator.dart';
import 'package:rain/domain/entities/city_search_result.dart';

class WeatherRemoteDatasource {
  /// When [dioLocation] is omitted, geocoding reuses [dio].
  WeatherRemoteDatasource({
    required Dio dio,
    Dio? dioLocation,
    AirQualityRemoteDatasource? airQuality,
  }) : _dio = dio,
       _dioLocation = dioLocation ?? dio,
       _airQuality = airQuality ?? AirQualityRemoteDatasource(dio: dio);

  final Dio _dio;
  final Dio _dioLocation;
  final AirQualityRemoteDatasource _airQuality;
  final Map<String, Future<(WeatherDataApi, AirQualityDataApi?, int)>>
  _weatherAndAqInFlight = {};

  static const String _weatherParams =
      'hourly=temperature_2m,relativehumidity_2m,apparent_temperature,precipitation,rain,weathercode,surface_pressure,visibility,evapotranspiration,windspeed_10m,winddirection_10m,windgusts_10m,cloudcover,uv_index,dewpoint_2m,precipitation_probability,shortwave_radiation'
      '&daily=weathercode,temperature_2m_max,temperature_2m_min,apparent_temperature_max,apparent_temperature_min,sunrise,sunset,moonrise,moonset,moon_phase,precipitation_sum,precipitation_probability_max,windspeed_10m_max,windgusts_10m_max,uv_index_max,rain_sum,winddirection_10m_dominant'
      '&forecast_days=12&timezone=auto';

  String _buildWeatherUrl(double lat, double lon) {
    final forecastLat = GeoCoordinates.forForecast(lat);
    final forecastLon = GeoCoordinates.forForecast(lon);
    return 'https://api.open-meteo.com/v1/forecast?latitude=$forecastLat&longitude=$forecastLon&$_weatherParams';
  }

  /// Identical in-flight coordinates share one request; AQ may soft-fail, and weather returns before slow AQ so a later backfill can fill AQI.
  Future<(WeatherDataApi, AirQualityDataApi?, int clockSkewSeconds)>
  _fetchWeatherAndAq(double lat, double lon) {
    final key =
        '${GeoCoordinates.forForecast(lat)},${GeoCoordinates.forForecast(lon)}';
    final existing = _weatherAndAqInFlight[key];
    if (existing != null) return existing;

    final future = _fetchWeatherAndAqOnce(lat, lon);
    _weatherAndAqInFlight[key] = future;
    unawaited(
      future.then<void>((_) {}, onError: (_) {}).whenComplete(() {
        if (identical(_weatherAndAqInFlight[key], future)) {
          _weatherAndAqInFlight.remove(key);
        }
      }),
    );
    return future;
  }

  Future<(WeatherDataApi, AirQualityDataApi?, int clockSkewSeconds)>
  _fetchWeatherAndAqOnce(double lat, double lon) async {
    final weatherFuture = getWithDeadline(
      _dio,
      _buildWeatherUrl(lat, lon),
      options: Options(responseType: ResponseType.plain),
    );
    final aqCompleter = Completer<AirQualityDataApi?>();
    unawaited(
      _airQuality
          .fetchAirQuality(lat, lon)
          .then(
            aqCompleter.complete,
            onError: (_) {
              if (!aqCompleter.isCompleted) aqCompleter.complete(null);
            },
          ),
    );
    final weatherResponse = await weatherFuture;
    final serverUtc = parseHttpDate(weatherResponse.headers.value('date'));
    final skew = serverUtc == null ? 0 : clockSkewSeconds(serverUtc);
    final weatherPayload = weatherResponse.data;
    final weatherData = await decodeWeatherPayloadInIsolate(weatherPayload);
    await Future<void>.value();
    final aqData = aqCompleter.isCompleted ? await aqCompleter.future : null;
    return (weatherData, aqData, skew);
  }

  Future<MainWeatherCache> fetchWeather(double lat, double lon) async {
    if (!GeoCoordinates.isValid(lat, lon)) {
      throw const FormatException('Invalid coordinates');
    }
    try {
      final (weatherData, aqData, skew) = await _fetchWeatherAndAq(lat, lon);
      final cache = WeatherMapper.toMainWeatherCache(
        weatherData,
        clockSkewSeconds: skew,
        lat: lat,
        lon: lon,
      );
      if (!WeatherCacheValidator.hasMainDisplayData(
        DomainMapper.forecastToDomain(cache),
      )) {
        throw const FormatException('Incomplete weather API response');
      }
      if (aqData != null) {
        AirQualityMapper.merge(cache, aqData);
      }
      return cache;
    } catch (e, stackTrace) {
      debugLogError('WeatherRemoteDatasource.fetchWeather', e, stackTrace);
      rethrow;
    }
  }

  Future<AirQualityDataApi?> fetchAirQuality(double lat, double lon) =>
      _airQuality.fetchAirQuality(lat, lon);

  /// Returns false when the AQ request soft-fails.
  Future<bool> mergeAirQualityInto(
    MainWeatherCache cache,
    double lat,
    double lon,
  ) async {
    final aqData = await fetchAirQuality(lat, lon);
    if (aqData == null) return false;
    AirQualityMapper.merge(cache, aqData);
    return true;
  }

  Future<WeatherCard> fetchWeatherCard(
    double lat,
    double lon,
    String city,
    String district,
  ) async {
    try {
      final (weatherData, aqData, skew) = await _fetchWeatherAndAq(lat, lon);
      final card = WeatherMapper.toWeatherCard(
        weatherData,
        lat,
        lon,
        city,
        district,
        clockSkewSeconds: skew,
      );
      if (!WeatherCacheValidator.hasHourlyTimestamps(card.time)) {
        throw const FormatException('Incomplete weather API response');
      }
      if (aqData != null) {
        AirQualityMapper.merge(card, aqData);
      }
      return card;
    } catch (e, stackTrace) {
      debugLogError('WeatherRemoteDatasource.fetchWeatherCard', e, stackTrace);
      rethrow;
    }
  }

  Future<Iterable<CitySearchResult>> searchCities(
    String query,
    String? languageCode,
  ) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '5',
      if (languageCode != null && languageCode.isNotEmpty)
        'language': languageCode,
      'format': 'json',
    });
    try {
      final response = await getWithDeadline(_dioLocation, uri.toString());
      if (response.statusCode == 200) {
        final cityData = CityApi.fromJson(response.data);
        return cityData.results.map(
          (e) => CitySearchResult(
            admin1: e.admin1,
            name: e.name,
            latitude: e.latitude,
            longitude: e.longitude,
          ),
        );
      }
      throw Exception('Failed to load suggestions');
    } catch (e, stackTrace) {
      debugLogError('WeatherRemoteDatasource.searchCities', e, stackTrace);
      rethrow;
    }
  }

  /// Nominatim reverse-geocode fallback when platform geocoding fails.
  Future<({String city, String district})?> reverseGeocode(
    double lat,
    double lon, {
    String? languageCode,
  }) async {
    final nominatimUri = Uri.parse(AppConstants.nominatimReverseUrl);
    final uri = nominatimUri.replace(
      queryParameters: {
        'lat': '$lat',
        'lon': '$lon',
        'format': 'json',
        'addressdetails': '1',
        if (languageCode != null && languageCode.isNotEmpty)
          'accept-language': languageCode,
      },
    );
    try {
      final response = await getWithDeadline(
        _dioLocation,
        uri.toString(),
        options: Options(
          headers: {'User-Agent': AppConstants.nominatimUserAgent},
        ),
      );
      if (response.statusCode != 200) return null;
      return _parseNominatimLabels(response.data);
    } catch (e, stackTrace) {
      debugLogError('WeatherRemoteDatasource.reverseGeocode', e, stackTrace);
      return null;
    }
  }

  @visibleForTesting
  static ({String city, String district})? parseNominatimLabels(dynamic data) {
    if (data is! Map) return null;
    final address = data['address'];
    if (address is! Map) return null;

    final city = firstNonEmptyLocationLabel([
      address['city'] as String?,
      address['town'] as String?,
      address['village'] as String?,
      address['municipality'] as String?,
      address['hamlet'] as String?,
      address['suburb'] as String?,
      address['county'] as String?,
    ]);
    final district = firstNonEmptyLocationLabel([
      address['state'] as String?,
      address['region'] as String?,
      address['state_district'] as String?,
      address['country'] as String?,
    ]);

    if (city.isEmpty && district.isEmpty) return null;
    return (city: city, district: district);
  }

  ({String city, String district})? _parseNominatimLabels(dynamic data) =>
      parseNominatimLabels(data);
}
