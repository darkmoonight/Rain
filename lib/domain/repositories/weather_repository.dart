import 'package:rain/domain/entities/city_search_result.dart';
import 'package:rain/domain/entities/geo_place.dart';
import 'package:rain/domain/entities/weather_forecast.dart';

abstract class WeatherRepository {
  Future<WeatherForecast> fetchWeather(double lat, double lon);

  Future<Iterable<CitySearchResult>> searchCities(
    String query,
    String? languageCode,
  );

  Future<({String city, String district})?> reverseGeocode(
    double lat,
    double lon, {
    String? languageCode,
  });

  Future<bool> hasLocationCache();

  Future<bool> isMainWeatherEmpty();

  Future<({WeatherForecast? weather, GeoPlace? location})> readCache();

  Future<void> writeCache(WeatherForecast weather, GeoPlace location);

  /// Returns null when the cache is missing, already has AQI, or AQ soft-failed.
  Future<WeatherForecast?> backfillMainAirQuality(double lat, double lon);

  Future<bool> isCacheExpired(DateTime expiry);

  Future<void> clearMainAndLocation();

  /// Leaves location data intact.
  Future<void> clearMainOnly();
}
