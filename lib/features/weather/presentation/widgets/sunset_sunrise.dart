import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/core/weather/weather_icon_theme.dart';
import 'package:rain/i18n/tr.dart';

/// Sunrise/sunset card with optional daylight length under a divider.
class SunsetSunrise extends ConsumerWidget {
  const SunsetSunrise({
    super.key,
    required this.timeSunrise,
    required this.timeSunset,
  });

  final String timeSunrise;
  final String timeSunset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(
      settingsProvider.select((s) => (s.timeformat, s.weatherIconTheme)),
    );
    final settings = ref.read(settingsProvider);
    final statusData = StatusData(settings: settings);
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final themeId = settings.weatherIconTheme;
    final dayLength = TimeIndexHelper.daylightDuration(timeSunrise, timeSunset);

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.cardBottomMargin),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _sunColumn(
                  label: 'sunrise'.tr,
                  time: statusData.getTimeFormat(timeSunrise),
                  imagePath: WeatherIconTheme.asset(
                    'sunrise.png',
                    themeId: themeId,
                  ),
                  labelStyle: textTheme.titleSmall,
                  timeStyle: textTheme.titleLarge,
                ),
                _sunColumn(
                  label: 'sunset'.tr,
                  time: statusData.getTimeFormat(timeSunset),
                  imagePath: WeatherIconTheme.asset(
                    'sunset.png',
                    themeId: themeId,
                  ),
                  labelStyle: textTheme.titleSmall,
                  timeStyle: textTheme.titleLarge,
                ),
              ],
            ),
            if (dayLength != null) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppConstants.spacingM),
                child: Divider(height: 1),
              ),
              Text(
                _dayLengthLabel(context, dayLength),
                style: textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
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

  Widget _sunColumn({
    required String label,
    required String time,
    required String imagePath,
    required TextStyle? labelStyle,
    required TextStyle? timeStyle,
  }) => Expanded(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 5,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(label, style: labelStyle, overflow: TextOverflow.ellipsis),
              Text(time, style: timeStyle),
            ],
          ),
        ),
        Flexible(child: Image.asset(imagePath, scale: 10)),
      ],
    ),
  );
}
