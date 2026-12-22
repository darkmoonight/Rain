import 'package:rain/i18n/tr.dart';

/// Chartable hourly metrics; wind direction is excluded.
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

  String get label => name.tr;

  bool get useBarChart =>
      this == HourlyChartMetric.precipitation || this == HourlyChartMetric.rain;

  static HourlyChartMetric? fromDescLabelKey(String labelKey) =>
      values.asNameMap()[labelKey];
}
