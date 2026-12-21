import 'package:rain/domain/entities/entities.dart';

/// Validates persisted main-weather cache rows.
class WeatherCacheValidator {
  const WeatherCacheValidator._();

  /// True when [time] has at least one hourly forecast timestamp.
  static bool hasHourlyTimestamps(List<String>? time) =>
      time != null && time.isNotEmpty;

  /// True when [cache] has the hourly and daily fields required by the main screen.
  static bool hasMainDisplayData(WeatherForecast cache) =>
      cache.hasDisplayableForecast;

  /// True when [cache] has the fields required to build forecast notification slots.
  static bool hasNotificationSlotData(WeatherForecast cache) {
    if (!hasHourlyTimestamps(cache.time)) return false;
    final daily = cache.timeDaily;
    if (daily == null || daily.isEmpty) return false;
    if (cache.temperature2M == null || cache.temperature2M!.isEmpty) {
      return false;
    }
    if (cache.weathercode == null || cache.weathercode!.isEmpty) return false;
    if (cache.sunrise == null || cache.sunset == null) return false;
    return cache.hasConsistentHourly && cache.hasConsistentDaily;
  }

  /// True when [cache] can drive the ongoing current-weather notification.
  static bool hasPersistentNotificationData(WeatherForecast cache) =>
      hasNotificationSlotData(cache) && cache.timezone != null;

  /// True when max temperature suggests values were stored as Fahrenheit, not Celsius.
  static bool isLikelyFahrenheit(WeatherForecast cache) {
    final temps = cache.temperature2M;
    if (temps == null || temps.isEmpty) return false;

    var max = temps.first;
    for (final temp in temps) {
      if (temp > max) max = temp;
    }
    return max > 60;
  }
}
