import 'package:rain/core/utils/list_safe_at.dart';
import 'package:rain/core/weather/aqi_helper.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/unit_converter.dart';
import 'package:rain/domain/entities/app_settings.dart';
import 'package:rain/domain/entities/saved_place.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_metric.dart';
import 'package:rain/i18n/tr.dart';

/// One hourly sample for a chart series.
class HourlyChartPoint {
  const HourlyChartPoint({required this.timeIso, required this.value});

  final String timeIso;
  final double? value;
}

/// Extracts and formats a day's hourly series for [HourlyChartMetric].
class HourlyChartSeries {
  HourlyChartSeries._();

  /// Hour indices covering [dayIndex] (typically 24 slots).
  static List<int> dayHourIndices(SavedPlace card, int dayIndex) {
    final times = card.time;
    if (times == null || times.isEmpty) return const [];

    final start = dayIndex * 24;
    if (start >= times.length) return const [];

    final end = (start + 24).clamp(0, times.length);
    return [for (var i = start; i < end; i++) i];
  }

  /// Raw API values for [metric] over [dayIndex]'s hours.
  static List<HourlyChartPoint> slice(
    SavedPlace card,
    int dayIndex,
    HourlyChartMetric metric, {
    AppSettings? settings,
  }) {
    final indices = dayHourIndices(card, dayIndex);
    return [
      for (final i in indices)
        HourlyChartPoint(
          timeIso: card.time.at(i) ?? '',
          value: _rawValue(card, metric, i, settings),
        ),
    ];
  }

  /// Converted Y values in the user's preferred units (nulls preserved).
  static List<HourlyChartPoint> convert(
    List<HourlyChartPoint> raw,
    HourlyChartMetric metric,
    AppSettings settings,
  ) {
    return [
      for (final point in raw)
        HourlyChartPoint(
          timeIso: point.timeIso,
          value: _convert(point.value, metric, settings),
        ),
    ];
  }

  /// Tooltip label for a **raw API** [value] (StatusData applies units).
  static String formatRawValue(
    double? value,
    HourlyChartMetric metric,
    StatusData statusData,
  ) {
    if (value == null) return '—';
    switch (metric) {
      case HourlyChartMetric.temperature:
      case HourlyChartMetric.feels:
      case HourlyChartMetric.dewpoint:
        return statusData.getDegree(value);
      case HourlyChartMetric.precipitation:
      case HourlyChartMetric.rain:
      case HourlyChartMetric.evaporation:
        return statusData.getPrecipitation(value);
      case HourlyChartMetric.precipitationProbability:
      case HourlyChartMetric.humidity:
      case HourlyChartMetric.cloudcover:
        return '${value.round()}%';
      case HourlyChartMetric.uvIndex:
      case HourlyChartMetric.airQuality:
        return '${value.round()}';
      case HourlyChartMetric.wind:
      case HourlyChartMetric.windgusts:
        return statusData.getSpeed(value.round());
      case HourlyChartMetric.visibility:
        return statusData.getVisibility(value);
      case HourlyChartMetric.pressure:
        return statusData.getPressure(value.round());
      case HourlyChartMetric.shortwaveRadiation:
        return '${value.round()} ${'W/m2'.tr}';
    }
  }

  /// Formats the X-axis / tooltip time for a point.
  static String formatTime(String timeIso, StatusData statusData) =>
      statusData.getTimeFormat(timeIso);

  /// Index within the day slice of [hourIndex], or -1 if outside.
  static int highlightIndexInDay(SavedPlace card, int dayIndex, int hourIndex) {
    final indices = dayHourIndices(card, dayIndex);
    return indices.indexOf(hourIndex);
  }

  static double? _rawValue(
    SavedPlace card,
    HourlyChartMetric metric,
    int i,
    AppSettings? settings,
  ) {
    num? raw;
    switch (metric) {
      case HourlyChartMetric.temperature:
        raw = _at(card.temperature2M, i);
      case HourlyChartMetric.feels:
        raw = _at(card.apparentTemperature, i);
      case HourlyChartMetric.dewpoint:
        raw = _at(card.dewpoint2M, i);
      case HourlyChartMetric.precipitation:
        raw = _at(card.precipitation, i);
      case HourlyChartMetric.rain:
        raw = _at(card.rain, i);
      case HourlyChartMetric.precipitationProbability:
        raw = _at(card.precipitationProbability, i);
      case HourlyChartMetric.uvIndex:
        raw = _at(card.uvIndex, i);
      case HourlyChartMetric.wind:
        raw = _at(card.windspeed10M, i);
      case HourlyChartMetric.windgusts:
        raw = _at(card.windgusts10M, i);
      case HourlyChartMetric.humidity:
        raw = _at(card.relativehumidity2M, i);
      case HourlyChartMetric.cloudcover:
        raw = _at(card.cloudcover, i);
      case HourlyChartMetric.visibility:
        raw = _at(card.visibility, i);
      case HourlyChartMetric.pressure:
        raw = _at(card.surfacePressure, i);
      case HourlyChartMetric.shortwaveRadiation:
        raw = _at(card.shortwaveRadiation, i);
      case HourlyChartMetric.evaporation:
        final v = _at(card.evapotranspiration, i);
        raw = v?.abs();
      case HourlyChartMetric.airQuality:
        final standard = settings?.aqiStandard ?? AqiHelper.european;
        raw = AqiHelper.aqiAt(card, i, standard);
    }
    return raw?.toDouble();
  }

  static double? _convert(
    double? raw,
    HourlyChartMetric metric,
    AppSettings settings,
  ) {
    if (raw == null) return null;
    switch (metric) {
      case HourlyChartMetric.temperature:
      case HourlyChartMetric.feels:
      case HourlyChartMetric.dewpoint:
        return UnitConverter.convertTemperature(raw, settings)?.toDouble();
      case HourlyChartMetric.precipitation:
      case HourlyChartMetric.rain:
      case HourlyChartMetric.evaporation:
        if (settings.measurements == 'imperial') {
          return UnitConverter.mmToInch(raw);
        }
        return raw;
      case HourlyChartMetric.wind:
      case HourlyChartMetric.windgusts:
        if (settings.measurements == 'imperial') {
          return UnitConverter.kphToMph(raw);
        }
        if (settings.wind == 'm/s') {
          return UnitConverter.kphToMs(raw);
        }
        return raw;
      case HourlyChartMetric.visibility:
        if (settings.measurements == 'imperial') {
          return UnitConverter.metersToMiles(raw);
        }
        return UnitConverter.metersToKm(raw);
      case HourlyChartMetric.pressure:
        if (settings.pressure == 'mmHg') {
          return UnitConverter.hpaToMmHg(raw);
        }
        return raw;
      case HourlyChartMetric.precipitationProbability:
      case HourlyChartMetric.humidity:
      case HourlyChartMetric.cloudcover:
      case HourlyChartMetric.uvIndex:
      case HourlyChartMetric.shortwaveRadiation:
      case HourlyChartMetric.airQuality:
        return raw;
    }
  }

  static num? _at<T extends num>(List<T?>? list, int i) {
    if (list == null || i < 0 || i >= list.length) return null;
    return list[i];
  }
}
