import 'package:rain/domain/entities/entities.dart';

/// Detects and copies hourly air-quality series between forecasts / cards.
class AqiSeries {
  AqiSeries._();

  /// True when [europeanAqi] or [usAqi] has at least one non-null sample.
  static bool hasSeries({
    List<double?>? europeanAqi,
    List<double?>? usAqi,
  }) =>
      _hasNonNull(europeanAqi) || _hasNonNull(usAqi);

  /// Whether [forecast] carries a usable AQI series.
  static bool hasForecastSeries(WeatherForecast forecast) => hasSeries(
    europeanAqi: forecast.europeanAqi,
    usAqi: forecast.usAqi,
  );

  /// Whether [place] carries a usable AQI series.
  static bool hasPlaceSeries(SavedPlace place) => hasSeries(
    europeanAqi: place.europeanAqi,
    usAqi: place.usAqi,
  );

  /// Keeps previous AQI/pollutant fields when [incoming] has none.
  static WeatherForecast preserveForecast(
    WeatherForecast incoming,
    WeatherForecast? previous,
  ) {
    if (previous == null ||
        hasForecastSeries(incoming) ||
        !hasForecastSeries(previous)) {
      return incoming;
    }
    return incoming.copyWith(
      europeanAqi: previous.europeanAqi,
      usAqi: previous.usAqi,
      pm25: previous.pm25,
      pm10: previous.pm10,
      ozone: previous.ozone,
      co: previous.co,
      no2: previous.no2,
      so2: previous.so2,
    );
  }

  /// Keeps previous AQI/pollutant fields when [incoming] has none.
  static SavedPlace preservePlace(SavedPlace incoming, SavedPlace previous) {
    if (hasPlaceSeries(incoming) || !hasPlaceSeries(previous)) {
      return incoming;
    }
    return incoming.copyWith(
      europeanAqi: previous.europeanAqi,
      usAqi: previous.usAqi,
      pm25: previous.pm25,
      pm10: previous.pm10,
      ozone: previous.ozone,
      co: previous.co,
      no2: previous.no2,
      so2: previous.so2,
    );
  }

  static bool _hasNonNull(List<double?>? values) {
    if (values == null || values.isEmpty) return false;
    for (final v in values) {
      if (v != null) return true;
    }
    return false;
  }
}
