import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/weather/weather_icon_theme.dart';
import 'package:rain/features/weather/presentation/widgets/astro_time_column.dart';
import 'package:rain/i18n/tr.dart';

/// Sunrise and sunset times.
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
    ref.watch(unitFormatProvider);
    final statusData = ref.watch(statusDataProvider);
    final textTheme = Theme.of(context).textTheme;
    final themeId = ref.watch(
      settingsProvider.select((s) => s.weatherIconTheme),
    );

    return Row(
      spacing: AppConstants.spacingM,
      children: [
        AstroTimeColumn(
          label: 'sunrise'.tr,
          time: statusData.getTimeFormat(timeSunrise),
          imagePath: WeatherIconTheme.asset('sunrise.png', themeId: themeId),
          labelStyle: textTheme.titleSmall,
          timeStyle: textTheme.titleLarge,
        ),
        AstroTimeColumn(
          label: 'sunset'.tr,
          time: statusData.getTimeFormat(timeSunset),
          imagePath: WeatherIconTheme.asset('sunset.png', themeId: themeId),
          labelStyle: textTheme.titleSmall,
          timeStyle: textTheme.titleLarge,
        ),
      ],
    );
  }
}
