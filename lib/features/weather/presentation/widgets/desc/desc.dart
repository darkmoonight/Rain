import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:rain/core/utils/image_cache_size.dart';
import 'package:rain/core/widgets/metric_help_tooltip.dart';
import 'package:rain/domain/entities/saved_place.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_metric.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_sheet.dart';

/// Tappable grid cell for a single weather metric with optional help tooltip.
class DescWeather extends StatefulWidget {
  const DescWeather({
    super.key,
    required this.imageName,
    required this.value,
    required this.desc,
    this.message = '',
    this.chartMetric,
    this.weatherCard,
    this.dayIndex,
    this.hourIndex,
  });

  final String imageName;
  final String value;
  final String desc;
  final String? message;

  /// When set with [weatherCard]/[dayIndex], tap opens the hourly chart sheet.
  final HourlyChartMetric? chartMetric;
  final SavedPlace? weatherCard;
  final int? dayIndex;
  final int? hourIndex;

  /// Creates the [State] for [DescWeather].
  @override
  State<DescWeather> createState() => _DescWeatherState();
}

/// Manages tap-to-chart / label wrap and long-press help for one metric cell.
class _DescWeatherState extends State<DescWeather> {
  bool _compactLabel = true;

  bool get _canOpenChart =>
      widget.chartMetric != null &&
      widget.weatherCard != null &&
      widget.dayIndex != null;

  /// Tap opens chart when available; otherwise toggles label wrap.
  /// Long-press shows [MetricHelpTooltip] when [message] is set.
  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      height: 90,
      width: 100,
      child: _buildContent(Theme.of(context).textTheme),
    );

    return GestureDetector(
      onTap: () {
        if (_canOpenChart) {
          showHourlyChartSheet(
            context: context,
            weatherCard: widget.weatherCard!,
            dayIndex: widget.dayIndex!,
            metric: widget.chartMetric!,
            hourIndex: widget.hourIndex,
          );
          return;
        }
        setState(() => _compactLabel = !_compactLabel);
      },
      child: MetricHelpTooltip.maybe(message: widget.message, child: content),
    );
  }

  /// Builds the icon, value, and short label column.
  Widget _buildContent(TextTheme textTheme) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Image.asset(
        widget.imageName,
        width: 512 / 20,
        height: 512 / 20,
        cacheWidth: imageCachePixels(context, 512 / 20),
        cacheHeight: imageCachePixels(context, 512 / 20),
      ),
      const Gap(5),
      Text(
        widget.value,
        style: textTheme.labelLarge,
        overflow: TextOverflow.ellipsis,
      ),
      Expanded(
        child: Text(
          widget.desc,
          style: textTheme.bodySmall,
          overflow: _compactLabel
              ? TextOverflow.ellipsis
              : TextOverflow.visible,
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );
}
