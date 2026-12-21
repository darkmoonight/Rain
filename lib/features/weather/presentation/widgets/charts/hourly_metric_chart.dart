import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/domain/entities/app_settings.dart';
import 'package:rain/domain/entities/saved_place.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_metric.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_series.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_metric_chart_plot.dart';

/// Line or bar chart for one [HourlyChartMetric] over a forecast day.
class HourlyMetricChart extends ConsumerStatefulWidget {
  const HourlyMetricChart({
    super.key,
    required this.weatherCard,
    required this.dayIndex,
    required this.metric,
    this.hourIndex,
    this.height = 180,
  });

  final SavedPlace weatherCard;
  final int dayIndex;
  final HourlyChartMetric metric;
  final int? hourIndex;
  final double height;

  @override
  ConsumerState<HourlyMetricChart> createState() => _HourlyMetricChartState();
}

class _HourlyMetricChartState extends ConsumerState<HourlyMetricChart> {
  List<HourlyChartPoint>? _cachedRaw;
  List<HourlyChartPoint>? _cachedPoints;
  Object? _cacheKey;

  void _ensureSeriesCache(AppSettings settings) {
    final cacheKey = (
      widget.weatherCard,
      widget.dayIndex,
      widget.metric,
      settings.degrees,
      settings.roundDegree,
      settings.measurements,
      settings.wind,
      settings.pressure,
      settings.timeformat,
    );
    if (_cacheKey == cacheKey && _cachedRaw != null && _cachedPoints != null) {
      return;
    }
    _cacheKey = cacheKey;
    _cachedRaw = HourlyChartSeries.slice(
      widget.weatherCard,
      widget.dayIndex,
      widget.metric,
      settings: settings,
    );
    _cachedPoints = HourlyChartSeries.convert(
      _cachedRaw!,
      widget.metric,
      settings,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(
      settingsProvider.select(
        (s) => (
          s.degrees,
          s.roundDegree,
          s.measurements,
          s.wind,
          s.pressure,
          s.timeformat,
        ),
      ),
    );
    final fullSettings = ref.read(settingsProvider);
    _ensureSeriesCache(fullSettings);
    final statusData = ref.watch(statusDataProvider);
    final raw = _cachedRaw!;
    final points = _cachedPoints!;
    final weatherCard = widget.weatherCard;
    final dayIndex = widget.dayIndex;
    final metric = widget.metric;
    final hourIndex = widget.hourIndex;
    final height = widget.height;

    if (points.isEmpty || points.every((p) => p.value == null)) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            '—',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final selectedHour = hourIndex;
    final highlight = selectedHour == null
        ? -1
        : HourlyChartSeries.highlightIndexInDay(
            weatherCard,
            dayIndex,
            selectedHour,
          );

    return HourlyMetricChartPlot(
      raw: raw,
      points: points,
      metric: metric,
      statusData: statusData,
      highlight: highlight,
      height: height,
    );
  }
}
