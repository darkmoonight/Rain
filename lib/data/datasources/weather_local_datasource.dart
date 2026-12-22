import 'package:isar_community/isar.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/core/weather/aqi_series.dart';
import 'package:rain/data/mappers/air_quality_mapper.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/air_quality_api.dart';
import 'package:rain/data/models/db.dart';

class WeatherLocalDatasource {
  WeatherLocalDatasource(this._isar);

  final Isar _isar;

  Future<MainWeatherCache?> getMainWeather() =>
      _isar.mainWeatherCaches.where().findFirst();

  Future<LocationCache?> getLocation() =>
      _isar.locationCaches.where().findFirst();

  /// Writes weather and location in one transaction.
  Future<void> saveMainWeather(
    MainWeatherCache weather,
    LocationCache location,
  ) async {
    await _isar.writeTxn(() async {
      final existingWeather = await _isar.mainWeatherCaches.where().findFirst();
      if (existingWeather != null) {
        weather.id = existingWeather.id;
      }
      final existingLocation = await _isar.locationCaches.where().findFirst();
      if (existingLocation != null) {
        location.id = existingLocation.id;
      }
      await _isar.mainWeatherCaches.put(weather);
      await _isar.locationCaches.put(location);
    });
  }

  /// Merges air quality only if the cached location still matches.
  Future<MainWeatherCache?> mergeAirQualityIfCurrent({
    required double lat,
    required double lon,
    required AirQualityDataApi aqData,
  }) async {
    MainWeatherCache? updated;
    await _isar.writeTxn(() async {
      final weather = await _isar.mainWeatherCaches.where().findFirst();
      final location = await _isar.locationCaches.where().findFirst();
      if (weather == null || location == null) return;
      if (!GeoCoordinates.same(location.lat, location.lon, lat, lon)) return;
      final domain = DomainMapper.forecastToDomain(weather);
      if (AqiSeries.hasForecastSeries(domain)) return;
      AirQualityMapper.merge(weather, aqData);
      await _isar.mainWeatherCaches.put(weather);
      updated = weather;
    });
    return updated;
  }

  /// False when no cache row exists.
  Future<bool> isMainWeatherExpired(DateTime expiry) async {
    final weather = await getMainWeather();
    if (weather == null) return false;
    final timestamp = weather.timestamp;
    return timestamp == null || timestamp.isBefore(expiry);
  }

  Future<bool> isMainWeatherEmpty() =>
      _isar.mainWeatherCaches.where().isEmpty();

  Future<bool> hasLocationCache() async =>
      !(await _isar.locationCaches.where().isEmpty());

  Future<void> deleteMainWeather() async {
    await _isar.writeTxn(() => _isar.mainWeatherCaches.where().deleteAll());
  }

  Future<void> deleteLocation() async {
    await _isar.writeTxn(() => _isar.locationCaches.where().deleteAll());
  }
}
