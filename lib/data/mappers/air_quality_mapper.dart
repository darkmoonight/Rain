import 'package:rain/data/models/air_quality_api.dart';
import 'package:rain/data/models/db.dart';

class AirQualityMapper {
  AirQualityMapper._();

  /// Normalizes hourly stamps to `yyyy-MM-ddTHH:mm`.
  static String _normalizeHourKey(String raw) {
    final t = raw.indexOf('T');
    if (t < 0 || raw.length < t + 6) return raw;
    return raw.substring(0, t + 6);
  }

  /// Aligns by normalized timestamp, then zips by index if nothing matches.
  static List<T?>? _alignByTime<T>(
    List<String>? weatherTimes,
    List<String>? aqTimes,
    List<T?>? source,
  ) {
    if (weatherTimes == null || aqTimes == null || source == null) return null;

    final indexByTime = <String, int>{
      for (var i = 0; i < aqTimes.length; i++) _normalizeHourKey(aqTimes[i]): i,
    };

    final byTime = List<T?>.generate(weatherTimes.length, (i) {
      final aqIndex = indexByTime[_normalizeHourKey(weatherTimes[i])];
      return aqIndex == null ? null : source[aqIndex];
    });

    final matched = byTime.where((v) => v != null).length;
    if (matched > 0) return byTime;

    final overlap = weatherTimes.length < source.length
        ? weatherTimes.length
        : source.length;
    return List<T?>.generate(weatherTimes.length, (i) {
      if (i >= overlap) return null;
      return source[i];
    });
  }

  static void merge(Object target, AirQualityDataApi data) {
    final weatherTimes = switch (target) {
      MainWeatherCache cache => cache.time,
      WeatherCard card => card.time,
      _ => null,
    };
    if (weatherTimes == null) return;

    final hourly = data.hourly;
    final aqTimes = hourly.time;
    _writeFields(
      target,
      europeanAqi: _alignByTime(weatherTimes, aqTimes, hourly.europeanAqi),
      usAqi: _alignByTime(weatherTimes, aqTimes, hourly.usAqi),
      pm25: _alignByTime(weatherTimes, aqTimes, hourly.pm25),
      pm10: _alignByTime(weatherTimes, aqTimes, hourly.pm10),
      ozone: _alignByTime(weatherTimes, aqTimes, hourly.ozone),
      co: _alignByTime(weatherTimes, aqTimes, hourly.co),
      no2: _alignByTime(weatherTimes, aqTimes, hourly.no2),
      so2: _alignByTime(weatherTimes, aqTimes, hourly.so2),
    );
  }

  static void _writeFields(
    Object target, {
    required List<double?>? europeanAqi,
    required List<double?>? usAqi,
    required List<double?>? pm25,
    required List<double?>? pm10,
    required List<double?>? ozone,
    required List<double?>? co,
    required List<double?>? no2,
    required List<double?>? so2,
  }) {
    void assign(dynamic model) {
      model
        ..europeanAqi = europeanAqi
        ..usAqi = usAqi
        ..pm25 = pm25
        ..pm10 = pm10
        ..ozone = ozone
        ..co = co
        ..no2 = no2
        ..so2 = so2;
    }

    switch (target) {
      case MainWeatherCache cache:
        assign(cache);
      case WeatherCard card:
        assign(card);
    }
  }
}
