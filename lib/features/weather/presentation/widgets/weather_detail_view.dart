import 'package:material_ui/material_ui.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_charts_card.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_container.dart';
import 'package:rain/features/weather/presentation/widgets/weather_hourly_sections.dart';
import 'package:rain/features/weather/presentation/widgets/hourly.dart';
import 'package:rain/features/weather/presentation/widgets/hourly_strip.dart';
import 'package:rain/features/weather/presentation/widgets/now.dart';
import 'package:rain/features/weather/presentation/widgets/sunset_sunrise.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:rain/domain/entities/entities.dart';

/// Scrollable weather detail layout shared by the main and city detail screens.
///
/// Phone: single column. Tablet+: one row with two stacks
/// (conditions + AQI + variables | daily + charts).
class WeatherDetailView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final sunrise = weatherCard.sunrise![dayIndex];
    final sunset = weatherCard.sunset![dayIndex];
    final tempMax = weatherCard.temperature2MMax![dayIndex]!;
    final tempMin = weatherCard.temperature2MMin![dayIndex]!;
    final clock = LocationClock.fromSavedPlace(weatherCard);
    final viewingCurrent = TimeIndexHelper.isCurrentTimeSlot(
      hourly: weatherCard.time!,
      daily: weatherCard.timeDaily!,
      clock: clock,
      hourIndex: hourIndex,
      dayIndex: dayIndex,
    );

    final now = Now(
      time: weatherCard.time![hourIndex],
      weather: weatherCard.weathercode![hourIndex],
      degree: weatherCard.temperature2M![hourIndex],
      feels: weatherCard.apparentTemperature![hourIndex]!,
      timeDay: sunrise,
      timeNight: sunset,
      tempMax: tempMax,
      tempMin: tempMin,
      updatedAt: weatherCard.timestamp,
      dayNightTime: viewingCurrent
          ? TimeIndexHelper.wallClockTimeString(clock)
          : null,
    );

    final hourlyStrip = HourlyStripCard(
      child: ScrollablePositionedList.separated(
        key: const PageStorageKey('hourly'),
        separatorBuilder: (_, _) => const HourlyStripSeparator(),
        scrollDirection: Axis.horizontal,
        itemScrollController: itemScrollController,
        itemCount: weatherCard.time!.length,
        itemBuilder: (ctx, i) {
          final day = (i / 24).floor();
          return HourlyStripTile(
            key: ValueKey('hour-$i-$hourIndex'),
            selected: i == hourIndex,
            onTap: () => onHourSelected(i, day),
            child: Hourly(
              time: weatherCard.time![i],
              weather: weatherCard.weathercode![i],
              degree: weatherCard.temperature2M![i],
              timeDay: weatherCard.sunrise![day],
              timeNight: weatherCard.sunset![day],
            ),
          );
        },
      ),
    );

    final sun = SunsetSunrise(timeSunrise: sunrise, timeSunset: sunset);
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
          sun,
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

    // Phone parity for the left stack: AQI sits under sunrise, then variables.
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
                children: [now, hourlyStrip, sun, hourlySections],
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
