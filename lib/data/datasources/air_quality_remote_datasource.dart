import 'dart:async';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:rain/core/network/rain_dio.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/core/utils/http_request.dart';
import 'package:rain/data/datasources/json_isolate_parsers.dart';
import 'package:rain/data/models/air_quality_api.dart';

class AirQualityRemoteDatasource {
  AirQualityRemoteDatasource({
    required this.dio,
    this.timeout = rainHttpTimeout,
  });

  final Dio dio;

  final Duration timeout;

  final Map<String, Future<AirQualityDataApi?>> _inFlight = {};

  static const _baseUrl =
      'https://air-quality-api.open-meteo.com/v1/air-quality'
      '?hourly=european_aqi,us_aqi,pm2_5,pm10,ozone,carbon_monoxide,nitrogen_dioxide,sulphur_dioxide'
      '&forecast_days=7&timezone=auto';

  /// Optional; failures must never fail the weather fetch, and identical in-flight coordinates share a request.
  Future<AirQualityDataApi?> fetchAirQuality(double lat, double lon) {
    if (!GeoCoordinates.isValid(lat, lon)) return Future.value(null);
    final key =
        '${GeoCoordinates.forForecast(lat)},${GeoCoordinates.forForecast(lon)}';
    final existing = _inFlight[key];
    if (existing != null) return existing;

    final future = _fetchAirQualityOnce(lat, lon);
    _inFlight[key] = future;
    unawaited(
      future.then<void>((_) {}, onError: (_) {}).whenComplete(() {
        if (identical(_inFlight[key], future)) {
          _inFlight.remove(key);
        }
      }),
    );
    return future;
  }

  Future<AirQualityDataApi?> _fetchAirQualityOnce(
    double lat,
    double lon,
  ) async {
    try {
      final response = await getWithDeadline(
        dio,
        '$_baseUrl&latitude=${GeoCoordinates.forForecast(lat)}&longitude=${GeoCoordinates.forForecast(lon)}',
        timeout: timeout,
        options: Options(responseType: ResponseType.plain),
      );
      final payload = response.data;
      return await Isolate.run(() => decodeAirQualityPayload(payload));
    } catch (e, stackTrace) {
      // Soft-fail.
      if (e is DioException || e is TimeoutException) {
        debugLogError('AirQualityRemoteDatasource.fetchAirQuality', e);
      } else {
        debugLogError(
          'AirQualityRemoteDatasource.fetchAirQuality',
          e,
          stackTrace,
        );
      }
      return null;
    }
  }
}
