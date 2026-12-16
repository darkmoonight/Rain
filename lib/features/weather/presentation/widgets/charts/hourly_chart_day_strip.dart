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
  final _itemKeys = <int, GlobalKey>{};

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

  void _scrollToSelected() {
    final ctx = _itemKeys[widget.dayIndex]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.4,
      duration: AppConstants.shortAnimation,
      curve: Curves.easeOutCubic,
    );
  }

  GlobalKey _keyFor(int index) => _itemKeys.putIfAbsent(index, GlobalKey.new);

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
        scrollDirection: Axis.horizontal,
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

          return KeyedSubtree(
            key: _keyFor(index),
            child: InkWell(
              onTap: () => widget.onDaySelected(index),
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingS,
                ),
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
              ),
            ),
          );
        },
      ),
    );
  }
}
