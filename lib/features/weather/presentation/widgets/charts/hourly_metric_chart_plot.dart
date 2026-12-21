import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_metric.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_series.dart';

/// Bar or line plot for one hourly metric.
class HourlyMetricChartPlot extends StatelessWidget {
  const HourlyMetricChartPlot({
    super.key,
    required this.raw,
    required this.points,
    required this.metric,
    required this.statusData,
    required this.highlight,
    required this.height,
  });

  final List<HourlyChartPoint> raw;
  final List<HourlyChartPoint> points;
  final HourlyChartMetric metric;
  final StatusData statusData;
  final int highlight;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = scheme.primary;
    final onSurface = scheme.onSurface;
    final tooltipBg = scheme.inverseSurface;
    final tooltipFg = scheme.onInverseSurface;
    final values = points.map((p) => p.value).whereType<double>().toList();
    final minY = values.reduce((a, b) => a < b ? a : b);
    final maxY = values.reduce((a, b) => a > b ? a : b);
    final pad = (maxY - minY).abs() < 0.001 ? 1.0 : (maxY - minY) * 0.15;
    final chartMaxY = maxY + pad;
    final tooltipStyle = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: tooltipFg);

    String tooltipText(int i) {
      if (i < 0 || i >= raw.length) return '';
      return '${HourlyChartSeries.formatTime(raw[i].timeIso, statusData)}\n'
          '${HourlyChartSeries.formatRawValue(raw[i].value, metric, statusData)}';
    }

    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppConstants.spacingS,
          right: AppConstants.spacingS,
        ),
        child: metric.useBarChart
            ? BarChart(
                BarChartData(
                  minY: 0,
                  maxY: chartMaxY <= 0 ? 1 : chartMaxY,
                  barGroups: [
                    for (var i = 0; i < points.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: points[i].value ?? 0,
                            color: i == highlight
                                ? color
                                : color.withValues(alpha: 0.55),
                            width: 6,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3),
                            ),
                          ),
                        ],
                      ),
                  ],
                  titlesData: _titles(context, points, onSurface),
                  gridData: _grid(context),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => tooltipBg,
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      tooltipMargin: 8,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final i = group.x;
                        if (i < 0 || i >= raw.length) return null;
                        return BarTooltipItem(
                          tooltipText(i),
                          tooltipStyle ?? TextStyle(color: tooltipFg),
                        );
                      },
                    ),
                  ),
                ),
              )
            : LineChart(
                LineChartData(
                  minY: minY - pad,
                  maxY: chartMaxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        for (var i = 0; i < points.length; i++)
                          if (points[i].value != null)
                            FlSpot(i.toDouble(), points[i].value!),
                      ],
                      isCurved: true,
                      color: color,
                      barWidth: 2.5,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) {
                          final selected = spot.x.round() == highlight;
                          return FlDotCirclePainter(
                            radius: selected ? 4 : 2,
                            color: color,
                            strokeWidth: selected ? 2 : 0,
                            strokeColor: scheme.surface,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                  titlesData: _titles(context, points, onSurface),
                  gridData: _grid(context),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => tooltipBg,
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      tooltipMargin: 8,
                      getTooltipItems: (touched) => touched.map((t) {
                        final i = t.x.round();
                        if (i < 0 || i >= raw.length) return null;
                        return LineTooltipItem(
                          tooltipText(i),
                          tooltipStyle ?? TextStyle(color: tooltipFg),
                        );
                      }).toList(),
                    ),
                  ),
                  extraLinesData: highlight >= 0
                      ? ExtraLinesData(
                          verticalLines: [
                            VerticalLine(
                              x: highlight.toDouble(),
                              color: color.withValues(alpha: 0.35),
                              strokeWidth: 1.5,
                              dashArray: [4, 4],
                            ),
                          ],
                        )
                      : null,
                ),
              ),
      ),
    );
  }

  FlTitlesData _titles(
    BuildContext context,
    List<HourlyChartPoint> points,
    Color onSurface,
  ) {
    final step = points.length > 12 ? 3 : 2;
    final axisStyle = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: onSurface.withValues(alpha: 0.6));
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          getTitlesWidget: (value, meta) => SizedBox(
            width: 36,
            child: Text(
              _compactY(value),
              textAlign: TextAlign.right,
              style: axisStyle,
            ),
          ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 1,
          getTitlesWidget: (value, meta) {
            final i = value.round();
            if (i < 0 || i >= points.length || i % step != 0) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                HourlyChartSeries.formatTime(points[i].timeIso, statusData),
                style: axisStyle,
              ),
            );
          },
        ),
      ),
    );
  }

  FlGridData _grid(BuildContext context) => FlGridData(
    show: true,
    drawVerticalLine: false,
    getDrawingHorizontalLine: (_) => FlLine(
      color: Theme.of(context).colorScheme.outlineVariant
          .withValues(alpha: 0.4),
      strokeWidth: 1,
    ),
  );

  String _compactY(double value) {
    if (value.abs() >= 100) return value.round().toString();
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toStringAsFixed(1);
  }
}
