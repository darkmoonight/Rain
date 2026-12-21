import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/core/i18n/locale_format_helper.dart';
import 'package:rain/core/theme/theme_text.dart';
import 'package:rain/core/utils/list_safe_at.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/core/widgets/app_back_button.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_charts_card.dart';
import 'package:rain/features/weather/presentation/widgets/desc/desc_container.dart';
import 'package:rain/features/weather/presentation/widgets/weather_hourly_sections.dart';
import 'package:rain/features/weather/presentation/widgets/hourly.dart';
import 'package:rain/features/weather/presentation/widgets/hourly_strip.dart';
import 'package:rain/features/weather/presentation/widgets/now.dart';
import 'package:rain/features/weather/presentation/widgets/astro_card.dart';
import 'package:rain/i18n/tr.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:rain/domain/entities/entities.dart';

/// Paged full-day weather detail opened from the daily forecast list or preview.
class DailyCardInfo extends ConsumerStatefulWidget {
  const DailyCardInfo({
    super.key,
    required this.weatherData,
    required this.index,
    this.initialHourOfDay = 0,
  });

  final SavedPlace weatherData;
  final int index;
  final int initialHourOfDay;

  @override
  ConsumerState<DailyCardInfo> createState() => _DailyCardInfoState();
}

/// Manages paging across all daily forecasts, hour selection, and detail sections.
class _DailyCardInfoState extends ConsumerState<DailyCardInfo> {
  late PageController pageController;
  int pageIndex = 0;
  int hourOfDay = 0;

  @override
  void initState() {
    super.initState();
    pageController = PageController(initialPage: widget.index);
    pageIndex = widget.index;
    hourOfDay = widget.initialHourOfDay;
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final timeDaily = widget.weatherData.timeDaily ?? [];

    return Scaffold(
      appBar: _buildAppBar(context, timeDaily, locale),
      body: SafeArea(
        child: PageView.builder(
          controller: pageController,
          onPageChanged: (index) => setState(() {
            pageIndex = index;
            hourOfDay = 0;
          }),
          itemCount: timeDaily.length,
          itemBuilder: (context, index) =>
              _buildPageContent(widget.weatherData, index),
        ),
      ),
    );
  }

  AppBar _buildAppBar(
    BuildContext context,
    List<DateTime> timeDaily,
    Locale locale,
  ) => AppBar(
    automaticallyImplyLeading: false,
    centerTitle: true,
    leading: const AppBackButton(),
    title: Text(
      LocaleFormatHelper.fullDateWithWeekday(
        timeDaily[pageIndex],
        locale.languageCode,
      ),
      style: ThemeText.appBarTitle(Theme.of(context)),
    ),
  );

  /// One day: now header, hourly strip, sun times, AQI, variable grids.
  Widget _buildPageContent(SavedPlace weatherData, int dayIndex) {
    final weatherCodeDaily = weatherData.weathercodeDaily?[dayIndex];
    final sunrise = weatherData.sunrise?[dayIndex];
    final sunset = weatherData.sunset?[dayIndex];
    if (weatherCodeDaily == null || sunrise == null || sunset == null) {
      return const SizedBox.shrink();
    }

    final startIndex = dayIndex * 24;
    final hourlyIndex = startIndex + hourOfDay;
    final aqiStandard = ref.watch(
      settingsProvider.select((s) => s.aqiStandard),
    );

    final now = _buildNowWidget(
      weatherData,
      dayIndex,
      startIndex,
      hourOfDay,
      sunrise,
      sunset,
    );
    final hourlyStrip = _buildHourlyList(
      weatherData,
      startIndex,
      sunrise,
      sunset,
    );
    final astro = AstroCard(
      timeSunrise: sunrise,
      timeSunset: sunset,
      moonrise: weatherData.moonrise.at(dayIndex),
      moonset: weatherData.moonset.at(dayIndex),
      moonPhase: weatherData.moonPhase.at(dayIndex),
    );
    final hourlySections = WeatherHourlySections(
      weatherCard: weatherData,
      hourIndex: hourlyIndex,
      aqiStandard: aqiStandard,
      hourlyVariablesExpanded: true,
    );
    final charts = HourlyChartsCard(
      weatherCard: weatherData,
      dayIndex: dayIndex,
      hourIndex: hourlyIndex,
      initiallyExpanded: true,
    );
    final dailyVars = DescContainer.fromDailySlot(
      card: weatherData,
      dayIndex: dayIndex,
      initiallyExpanded: true,
      title: 'dailyVariables'.tr,
    );

    final body = !ResponsiveUtils.preferWeatherSplit(context)
        ? ListView(
            children: [
              now,
              hourlyStrip,
              astro,
              hourlySections,
              charts,
              dailyVars,
            ],
          )
        : ListView(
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
                      children: [charts, dailyVars],
                    ),
                  ),
                ],
              ),
            ],
          );

    return ResponsiveCenter(
      maxWidth: ResponsiveUtils.getWeatherContentMaxWidth(context),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.getWeatherPagePadding(context),
        ),
        child: body,
      ),
    );
  }

  Widget _buildNowWidget(
    SavedPlace weatherData,
    int dayIndex,
    int startIndex,
    int hourOfDay,
    String sunrise,
    String sunset,
  ) {
    final slot = startIndex + hourOfDay;
    final weatherCode = weatherData.weathercode?[slot];
    final temperature = weatherData.temperature2M?[slot];
    final feels = weatherData.apparentTemperature?[slot];
    final time = weatherData.time?[slot];
    final tempMax = weatherData.temperature2MMax?[dayIndex];
    final tempMin = weatherData.temperature2MMin?[dayIndex];

    if (weatherCode == null ||
        temperature == null ||
        feels == null ||
        time == null ||
        tempMax == null ||
        tempMin == null) {
      return const SizedBox.shrink();
    }

    final clockSkew = ref.watch(
      settingsProvider.select((s) => s.clockSkewSeconds),
    );
    final clock = LocationClock.fromSavedPlace(
      weatherData,
      settingsClockSkewSeconds: clockSkew,
    );
    final viewingCurrent = TimeIndexHelper.isCurrentTimeSlot(
      hourly: weatherData.time!,
      daily: weatherData.timeDaily!,
      clock: clock,
      hourIndex: slot,
      dayIndex: dayIndex,
    );

    return Now(
      weather: weatherCode,
      degree: temperature,
      feels: feels,
      time: time,
      timeDay: sunrise,
      timeNight: sunset,
      tempMax: tempMax,
      tempMin: tempMin,
      updatedAt: weatherData.timestamp,
      dayNightTime: viewingCurrent
          ? TimeIndexHelper.wallClockTimeString(clock)
          : null,
    );
  }

  /// 24-hour strip for the current page; updates [hourOfDay] on tap.
  Widget _buildHourlyList(
    SavedPlace weatherData,
    int startIndex,
    String sunrise,
    String sunset,
  ) {
    final statusData = ref.watch(statusDataProvider);
    final statusWeather = ref.watch(statusWeatherProvider);
    final locale = ref.watch(localeProvider);
    return HourlyStripCard(
      child: ScrollablePositionedList.separated(
        separatorBuilder: (_, _) => const HourlyStripSeparator(),
        scrollDirection: Axis.horizontal,
        itemCount: 24,
        itemBuilder: (_, i) => _buildHourlyItem(
          weatherData,
          startIndex,
          i,
          sunrise,
          sunset,
          statusData: statusData,
          statusWeather: statusWeather,
          locale: locale,
        ),
      ),
    );
  }

  Widget _buildHourlyItem(
    SavedPlace weatherData,
    int startIndex,
    int i,
    String sunrise,
    String sunset, {
    required StatusData statusData,
    required StatusWeather statusWeather,
    required Locale locale,
  }) {
    final hourlyIndex = startIndex + i;
    final time = weatherData.time?[hourlyIndex];
    final weatherCode = weatherData.weathercode?[hourlyIndex];
    final temperature = weatherData.temperature2M?[hourlyIndex];

    if (time == null || weatherCode == null || temperature == null) {
      return const SizedBox.shrink();
    }

    return HourlyStripTile(
      key: ValueKey(i),
      selected: i == hourOfDay,
      onTap: () => setState(() => hourOfDay = i),
      child: Hourly(
        time: time,
        weather: weatherCode,
        degree: temperature,
        timeDay: sunrise,
        timeNight: sunset,
        statusData: statusData,
        statusWeather: statusWeather,
        locale: locale,
      ),
    );
  }
}
