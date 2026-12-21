import 'package:material_ui/material_ui.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/features/weather/presentation/widgets/astro_time_column.dart';
import 'package:rain/features/weather/presentation/widgets/moon_card.dart';
import 'package:rain/features/weather/presentation/widgets/sunset_sunrise.dart';
import 'package:rain/i18n/tr.dart';

/// Sunrise, sunset, and moon times.
class AstroCard extends StatelessWidget {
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

  bool get _hasMoon {
    final rise = moonrise?.trim() ?? '';
    final set = moonset?.trim() ?? '';
    return rise.isNotEmpty || set.isNotEmpty || moonPhase != null;
  }

  @override
  Widget build(BuildContext context) {
    final dayLength = TimeIndexHelper.daylightDuration(timeSunrise, timeSunset);
    final showFooter = dayLength != null || moonPhase != null;

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.cardBottomMargin),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.cardPaddingHorizontal,
          vertical: AppConstants.spacingXL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SunsetSunrise(timeSunrise: timeSunrise, timeSunset: timeSunset),
            if (_hasMoon) ...[
              const SizedBox(height: AppConstants.spacingXXL),
              MoonCard(moonrise: moonrise, moonset: moonset),
            ],
            if (showFooter) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppConstants.spacingM),
                child: Divider(height: 1),
              ),
              _AstroFooter(dayLength: dayLength, moonPhase: moonPhase),
            ],
          ],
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
    final phase = moonPhase;

    if (dayLabel != null && phase != null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final columnWidth =
              (constraints.maxWidth - AppConstants.spacingM) / 2;
          final inset = AstroTimeColumn.contentInset(columnWidth);
          final footerWidth = constraints.maxWidth - inset * 2;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: inset),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: footerWidth),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(dayLabel, style: captionStyle, maxLines: 1),
                    const SizedBox(width: AppConstants.spacingM),
                    MoonPhaseCaption(phase: phase),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return Center(
      child: dayLabel != null
          ? Text(dayLabel, style: captionStyle, textAlign: TextAlign.center)
          : MoonPhaseCaption(phase: phase!),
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
