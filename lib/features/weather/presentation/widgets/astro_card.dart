import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/core/weather/weather_icon_theme.dart';
import 'package:rain/features/weather/presentation/widgets/astro_time_column.dart';
import 'package:rain/features/weather/presentation/widgets/moon_card.dart';
import 'package:rain/i18n/tr.dart';

const Duration _astroSwitchDuration = Duration(milliseconds: 400);
const Curve _astroSwitchCurve = Curves.easeInOutCubic;

class AstroCard extends ConsumerStatefulWidget {
  const AstroCard({
    super.key,
    required this.timeSunrise,
    required this.timeSunset,
    this.moonrise,
    this.moonset,
    this.moonPhase,
  });

  final String timeSunrise;
  final String timeSunset;
  final String? moonrise;
  final String? moonset;
  final double? moonPhase;

  @override
  ConsumerState<AstroCard> createState() => _AstroCardState();
}

class _AstroCardState extends ConsumerState<AstroCard> {
  bool _moonTab = false;

  bool get _hasMoon {
    final rise = widget.moonrise?.trim() ?? '';
    final set = widget.moonset?.trim() ?? '';
    return rise.isNotEmpty || set.isNotEmpty || widget.moonPhase != null;
  }

  @override
  void didUpdateWidget(covariant AstroCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_hasMoon) _moonTab = false;
  }

  @override
  Widget build(BuildContext context) {
    final statusData = ref.watch(statusDataProvider);
    final textTheme = Theme.of(context).textTheme;
    final themeId = ref.watch(
      settingsProvider.select((s) => s.weatherIconTheme),
    );
    final showMoon = _hasMoon && _moonTab;
    final dayLength = TimeIndexHelper.daylightDuration(
      widget.timeSunrise,
      widget.timeSunset,
    );
    final showFooter = showMoon ? widget.moonPhase != null : dayLength != null;

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.cardBottomMargin),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppConstants.cardPaddingHorizontal,
          _hasMoon ? AppConstants.spacingXS : AppConstants.spacingL,
          AppConstants.cardPaddingHorizontal,
          AppConstants.spacingL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_hasMoon) ...[
              _AstroTabs(
                moonSelected: _moonTab,
                onSelect: (moon) => setState(() => _moonTab = moon),
              ),
              const _AstroFadeRule(),
              const SizedBox(height: AppConstants.spacingS),
            ],
            AnimatedSize(
              duration: _astroSwitchDuration,
              curve: _astroSwitchCurve,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: _astroSwitchDuration,
                switchInCurve: Curves.linear,
                switchOutCurve: Curves.linear,
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: [...previousChildren, ?currentChild],
                  );
                },
                transitionBuilder: (child, animation) {
                  final moonChild = child.key == const ValueKey(true);
                  final visible = animation.drive(
                    CurveTween(
                      curve: const Interval(0.5, 1, curve: _astroSwitchCurve),
                    ),
                  );
                  final offset = Tween<Offset>(
                    begin: Offset(moonChild ? 0.04 : -0.04, 0),
                    end: Offset.zero,
                  ).animate(visible);
                  return FadeTransition(
                    opacity: visible,
                    child: SlideTransition(position: offset, child: child),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(showMoon),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        spacing: AppConstants.spacingM,
                        children: showMoon
                            ? [
                                AstroTimeColumn(
                                  label: 'moonrise'.tr,
                                  time: _moonTime(
                                    statusData.getTimeFormat,
                                    widget.moonrise,
                                  ),
                                  imagePath: WeatherIconTheme.asset(
                                    'moonrise.png',
                                    themeId: themeId,
                                  ),
                                  labelStyle: textTheme.titleSmall,
                                  timeStyle: textTheme.titleLarge,
                                ),
                                AstroTimeColumn(
                                  label: 'moonset'.tr,
                                  time: _moonTime(
                                    statusData.getTimeFormat,
                                    widget.moonset,
                                  ),
                                  imagePath: WeatherIconTheme.asset(
                                    'moonset.png',
                                    themeId: themeId,
                                  ),
                                  labelStyle: textTheme.titleSmall,
                                  timeStyle: textTheme.titleLarge,
                                ),
                              ]
                            : [
                                AstroTimeColumn(
                                  label: 'sunrise'.tr,
                                  time: statusData.getTimeFormat(
                                    widget.timeSunrise,
                                  ),
                                  imagePath: WeatherIconTheme.asset(
                                    'sunrise.png',
                                    themeId: themeId,
                                  ),
                                  labelStyle: textTheme.titleSmall,
                                  timeStyle: textTheme.titleLarge,
                                ),
                                AstroTimeColumn(
                                  label: 'sunset'.tr,
                                  time: statusData.getTimeFormat(
                                    widget.timeSunset,
                                  ),
                                  imagePath: WeatherIconTheme.asset(
                                    'sunset.png',
                                    themeId: themeId,
                                  ),
                                  labelStyle: textTheme.titleSmall,
                                  timeStyle: textTheme.titleLarge,
                                ),
                              ],
                      ),
                      if (showFooter) ...[
                        const SizedBox(height: AppConstants.spacingS),
                        const _AstroFadeRule(),
                        const SizedBox(height: AppConstants.spacingS),
                        _AstroFooter(
                          dayLength: showMoon ? null : dayLength,
                          moonPhase: showMoon ? widget.moonPhase : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _moonTime(String Function(String) format, String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? '—' : format(trimmed);
  }
}

class _AstroFadeRule extends StatelessWidget {
  const _AstroFadeRule();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outlineVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingXL),
      child: SizedBox(
        height: 1,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0),
                color.withValues(alpha: 0.7),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AstroTabs extends StatelessWidget {
  const _AstroTabs({required this.moonSelected, required this.onSelect});

  final bool moonSelected;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _AstroTab(
            label: t.astro_sun,
            selected: !moonSelected,
            onTap: () => onSelect(false),
          ),
        ),
        Expanded(
          child: _AstroTab(
            label: t.astro_moon,
            selected: moonSelected,
            onTap: () => onSelect(true),
          ),
        ),
      ],
    );
  }
}

class _AstroTab extends StatelessWidget {
  const _AstroTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall!.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AstroFooter extends StatelessWidget {
  const _AstroFooter({required this.dayLength, required this.moonPhase});

  final Duration? dayLength;
  final double? moonPhase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final captionStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final dayLabel = dayLength == null
        ? null
        : _dayLengthLabel(context, dayLength!);

    return Center(
      child: dayLabel != null
          ? Text(dayLabel, style: captionStyle, textAlign: TextAlign.center)
          : MoonPhaseCaption(phase: moonPhase!),
    );
  }

  String _dayLengthLabel(BuildContext context, Duration dayLength) {
    final localizations = MaterialLocalizations.of(context);
    return t.day_length(
      hours: localizations.formatDecimal(dayLength.inHours),
      minutes: localizations.formatDecimal(
        dayLength.inMinutes % Duration.minutesPerHour,
      ),
    );
  }
}
