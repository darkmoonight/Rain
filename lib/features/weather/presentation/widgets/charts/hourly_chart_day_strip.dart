import 'package:material_ui/material_ui.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/i18n/locale_format_helper.dart';
import 'package:rain/domain/entities/saved_place.dart';
import 'package:rain/i18n/tr.dart';

/// Minimal calendar-style day strip for hourly weather charts.
class HourlyChartDayStrip extends StatefulWidget {
  const HourlyChartDayStrip({
    super.key,
    required this.weatherCard,
    required this.dayIndex,
    required this.onDaySelected,
  });

  final SavedPlace weatherCard;
  final int dayIndex;
  final ValueChanged<int> onDaySelected;

  @override
  State<HourlyChartDayStrip> createState() => _HourlyChartDayStripState();
}

class _HourlyChartDayStripState extends State<HourlyChartDayStrip> {
  static const _itemExtent = 48.0;

  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
  }

  @override
  void didUpdateWidget(HourlyChartDayStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dayIndex != widget.dayIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSelected() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final viewport = _scrollController.position.viewportDimension;
    final target =
        (widget.dayIndex * _itemExtent - (viewport - _itemExtent) / 2).clamp(
          0.0,
          max,
        );
    _scrollController.animateTo(
      target,
      duration: AppConstants.shortAnimation,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.weatherCard.timeDaily;
    if (days == null || days.isEmpty) return const SizedBox.shrink();

    final languageCode = LocaleSettings.instance.currentLocale.languageCode;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final today = DateUtils.dateOnly(DateTime.now());

    return SizedBox(
      height: 52,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemExtent: _itemExtent,
        itemCount: days.length,
        itemBuilder: (context, index) {
          final selected = index == widget.dayIndex;
          final date = DateUtils.dateOnly(days[index]);
          final isToday = date == today;
          final weekday = LocaleFormatHelper.weekdayAbbrev(date, languageCode);

          final weekdayColor = selected || isToday
              ? scheme.primary
              : scheme.onSurfaceVariant;
          final dayColor = selected
              ? scheme.onPrimary
              : isToday
              ? scheme.primary
              : scheme.onSurface;

          return InkWell(
            onTap: () => widget.onDaySelected(index),
            customBorder: const CircleBorder(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  weekday,
                  style: textTheme.labelSmall?.copyWith(
                    color: weekdayColor,
                    fontWeight: selected || isToday
                        ? FontWeight.w600
                        : FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: AppConstants.shortAnimation,
                  curve: Curves.easeOutCubic,
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? scheme.primary : Colors.transparent,
                  ),
                  child: Text(
                    '${date.day}',
                    style: textTheme.titleSmall?.copyWith(
                      color: dayColor,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
