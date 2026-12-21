import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/settings/app_settings_notifier.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_charts_card.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_container.dart';
import 'package:rain/features/weather/presentation/widgets/weather_hourly_sections.dart';
import 'package:rain/features/weather/presentation/widgets/hourly.dart';
import 'package:rain/features/weather/presentation/widgets/hourly_strip.dart';
import 'package:rain/features/weather/presentation/widgets/now.dart';
import 'package:rain/features/weather/presentation/widgets/astro_card.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:rain/core/utils/list_safe_at.dart';
import 'package:rain/domain/entities/entities.dart';

/// Scrollable weather detail layout shared by the main and city detail screens.
///
/// Phone: single column. Tablet+: one row with two stacks
/// (conditions + AQI + variables | daily + charts).
class WeatherDetailView extends ConsumerWidget {
  const WeatherDetailView({
    super.key,
    required this.weatherCard,
    required this.hourIndex,
    required this.dayIndex,
    required this.aqiStandard,
    required this.itemScrollController,
    required this.onHourSelected,
    this.showDailyTap,
  });

  final SavedPlace weatherCard;
  final int hourIndex;
  final int dayIndex;
  final String aqiStandard;
  final ItemScrollController itemScrollController;
  final void Function(int hour, int day) onHourSelected;
  final VoidCallback? showDailyTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final times = weatherCard.time;
    final timeDaily = weatherCard.timeDaily;
    if (times == null ||
        times.isEmpty ||
        timeDaily == null ||
        timeDaily.isEmpty) {
      return const SizedBox.shrink();
    }
    final sunrise = weatherCard.sunrise.at(dayIndex) ?? '';
    final sunset = weatherCard.sunset.at(dayIndex) ?? '';
    final tempMax = weatherCard.temperature2MMax.at(dayIndex) ?? 0;
    final tempMin = weatherCard.temperature2MMin.at(dayIndex) ?? 0;
    final clock = LocationClock.fromSavedPlace(weatherCard);
    final viewingCurrent = TimeIndexHelper.isCurrentTimeSlot(
      hourly: times,
      daily: timeDaily,
      clock: clock,
      hourIndex: hourIndex,
      dayIndex: dayIndex,
    );

    final now = Now(
      time: times.at(hourIndex) ?? '',
      weather: weatherCard.weathercode.at(hourIndex) ?? 0,
      degree: weatherCard.temperature2M.at(hourIndex) ?? 0,
      feels: weatherCard.apparentTemperature.at(hourIndex) ?? 0,
      timeDay: sunrise,
      timeNight: sunset,
      tempMax: tempMax,
      tempMin: tempMin,
      updatedAt: weatherCard.timestamp,
      dayNightTime: viewingCurrent
          ? TimeIndexHelper.wallClockTimeString(clock)
          : null,
    );

    final statusData = ref.watch(statusDataProvider);
    final statusWeather = ref.watch(statusWeatherProvider);
    final locale = ref.watch(localeProvider);
    final hourlyStrip = HourlyStripCard(
      child: ScrollablePositionedList.separated(
        key: const PageStorageKey('hourly'),
        separatorBuilder: (_, _) => const HourlyStripSeparator(),
        scrollDirection: Axis.horizontal,
        itemScrollController: itemScrollController,
        itemCount: times.length,
        itemBuilder: (ctx, i) {
          final day = (i / 24).floor();
          return HourlyStripTile(
            key: ValueKey(i),
            selected: i == hourIndex,
            onTap: () => onHourSelected(i, day),
            child: Hourly(
              time: times.at(i) ?? '',
              weather: weatherCard.weathercode.at(i) ?? 0,
              degree: weatherCard.temperature2M.at(i) ?? 0,
              timeDay: weatherCard.sunrise.at(day) ?? '',
              timeNight: weatherCard.sunset.at(day) ?? '',
              statusData: statusData,
              statusWeather: statusWeather,
              locale: locale,
            ),
          );
        },
      ),
    );

    final astro = AstroCard(
      timeSunrise: sunrise,
      timeSunset: sunset,
      moonrise: weatherCard.moonrise.at(dayIndex),
      moonset: weatherCard.moonset.at(dayIndex),
      moonPhase: weatherCard.moonPhase.at(dayIndex),
    );
    final daily = DailyContainer(
      weatherData: weatherCard,
      dayIndex: dayIndex,
      hourIndex: hourIndex,
      onTap: showDailyTap ?? () {},
    );

    if (!ResponsiveUtils.preferWeatherSplit(context)) {
      return ListView(
        children: [
          now,
          hourlyStrip,
          astro,
          WeatherHourlySections(
            weatherCard: weatherCard,
            hourIndex: hourIndex,
            aqiStandard: aqiStandard,
          ),
          HourlyChartsCard(
            weatherCard: weatherCard,
            dayIndex: dayIndex,
            hourIndex: hourIndex,
          ),
          daily,
        ],
      );
    }

    final hourlySections = WeatherHourlySections(
      weatherCard: weatherCard,
      hourIndex: hourIndex,
      aqiStandard: aqiStandard,
      hourlyVariablesExpanded: true,
    );
    final charts = HourlyChartsCard(
      weatherCard: weatherCard,
      dayIndex: dayIndex,
      hourIndex: hourIndex,
      initiallyExpanded: true,
    );

    return ListView(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [now, hourlyStrip, astro, hourlySections],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [daily, charts],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
