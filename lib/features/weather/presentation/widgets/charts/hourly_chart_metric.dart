import 'package:rain/i18n/tr.dart';

/// Chartable hourly weather metrics (excludes wind direction).
enum HourlyChartMetric {
  temperature,
  feels,
  dewpoint,
  precipitation,
  rain,
  precipitationProbability,
  uvIndex,
  wind,
  windgusts,
  humidity,
  cloudcover,
  visibility,
  pressure,
  shortwaveRadiation,
  evaporation,
  airQuality;

  /// i18n key for the metric label chip / sheet title.
  String get labelKey => name;

  /// Localized label for UI chips and sheet titles.
  String get label => labelKey.tr;

  /// Whether this metric is drawn as bars (amounts) vs a line.
  bool get useBarChart =>
      this == HourlyChartMetric.precipitation || this == HourlyChartMetric.rain;

  /// Maps a Desc grid label key to a chart metric, if chartable.
  static HourlyChartMetric? fromDescLabelKey(String labelKey) =>
      values.asNameMap()[labelKey];
}
