import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/widgets/collapsible_section.dart';
import 'package:rain/domain/entities/saved_place.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_day_strip.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_metric.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_metric_chart.dart';
import 'package:rain/i18n/tr.dart';

/// Collapsible day overview card with day/metric pickers and an hourly chart.
class HourlyChartsCard extends ConsumerStatefulWidget {
  const HourlyChartsCard({
    super.key,
    required this.weatherCard,
    required this.dayIndex,
    required this.hourIndex,
    this.initiallyExpanded = false,
  });

  final SavedPlace weatherCard;
  final int dayIndex;
  final int hourIndex;
  final bool initiallyExpanded;

  @override
  ConsumerState<HourlyChartsCard> createState() => _HourlyChartsCardState();
}

class _HourlyChartsCardState extends ConsumerState<HourlyChartsCard> {
  HourlyChartMetric _metric = HourlyChartMetric.temperature;
  late int _dayIndex;

  @override
  void initState() {
    super.initState();
    _dayIndex = widget.dayIndex;
  }

  @override
  void didUpdateWidget(HourlyChartsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dayIndex != widget.dayIndex) {
      _dayIndex = widget.dayIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hide = ref.watch(settingsProvider.select((s) => s.hideWeatherCharts));
    if (hide) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.cardBottomMargin),
      child: CollapsibleSection(
        initiallyExpanded: widget.initiallyExpanded,
        title: Text('weatherCharts'.tr, style: textTheme.labelLarge),
        child: Padding(
          padding: CollapsibleSection.cardBodyPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HourlyChartDayStrip(
                weatherCard: widget.weatherCard,
                dayIndex: _dayIndex,
                onDaySelected: (day) => setState(() => _dayIndex = day),
              ),
              const Gap(AppConstants.spacingM),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: HourlyChartMetric.values.length,
                  separatorBuilder: (_, _) => const Gap(AppConstants.spacingS),
                  itemBuilder: (context, index) {
                    final metric = HourlyChartMetric.values[index];
                    final selected = metric == _metric;
                    return FilterChip(
                      label: Text(metric.label),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _metric = metric),
                      selectedColor: scheme.primaryContainer,
                      backgroundColor: scheme.surfaceContainerHighest,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    );
                  },
                ),
              ),
              const Gap(AppConstants.spacingS),
              HourlyMetricChart(
                weatherCard: widget.weatherCard,
                dayIndex: _dayIndex,
                metric: _metric,
                hourIndex: widget.hourIndex,
                height: ResponsiveUtils.preferWeatherSplit(context) ? 240 : 180,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
