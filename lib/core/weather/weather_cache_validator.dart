import 'package:rain/domain/entities/entities.dart';

class WeatherCacheValidator {
  const WeatherCacheValidator._();

  static bool hasHourlyTimestamps(List<String>? time) =>
      time != null && time.isNotEmpty;

  static bool hasMainDisplayData(WeatherForecast cache) =>
      cache.hasDisplayableForecast;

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

  static bool hasPersistentNotificationData(WeatherForecast cache) =>
      hasNotificationSlotData(cache) && cache.timezone != null;

  /// Hourly max above 60 is treated as Fahrenheit rather than Celsius.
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
