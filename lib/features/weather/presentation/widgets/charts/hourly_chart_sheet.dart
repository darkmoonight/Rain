import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/domain/entities/saved_place.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_day_strip.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_metric.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_metric_chart.dart';

/// Shows a modal bottom sheet with an hourly chart for [metric].
Future<void> showHourlyChartSheet({
  required BuildContext context,
  required SavedPlace weatherCard,
  required int dayIndex,
  required HourlyChartMetric metric,
  int? hourIndex,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _HourlyChartSheetBody(
      weatherCard: weatherCard,
      initialDayIndex: dayIndex,
      metric: metric,
      hourIndex: hourIndex,
    ),
  );
}

class _HourlyChartSheetBody extends StatefulWidget {
  const _HourlyChartSheetBody({
    required this.weatherCard,
    required this.initialDayIndex,
    required this.metric,
    this.hourIndex,
  });

  final SavedPlace weatherCard;
  final int initialDayIndex;
  final HourlyChartMetric metric;
  final int? hourIndex;

  @override
  State<_HourlyChartSheetBody> createState() => _HourlyChartSheetBodyState();
}

class _HourlyChartSheetBodyState extends State<_HourlyChartSheetBody> {
  late int _dayIndex;

  @override
  void initState() {
    super.initState();
    _dayIndex = widget.initialDayIndex;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppConstants.spacingL,
        0,
        AppConstants.spacingL,
        AppConstants.spacingL + bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.metric.label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Gap(AppConstants.spacingM),
          HourlyChartDayStrip(
            weatherCard: widget.weatherCard,
            dayIndex: _dayIndex,
            onDaySelected: (day) => setState(() => _dayIndex = day),
          ),
          const Gap(AppConstants.spacingM),
          HourlyMetricChart(
            weatherCard: widget.weatherCard,
            dayIndex: _dayIndex,
            metric: widget.metric,
            hourIndex: widget.hourIndex,
            height: 220,
          ),
        ],
      ),
    );
  }
}
