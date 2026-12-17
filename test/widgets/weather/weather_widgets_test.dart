import '../../helpers/fixtures.dart';
import '../../helpers/test_bootstrap.dart';
import '../../helpers/widget_test_harness.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/weather/presentation/widgets/desc/desc.dart';
import 'package:rain/features/weather/presentation/widgets/desc/desc_container.dart';
import 'package:rain/features/weather/presentation/widgets/hourly.dart';
import 'package:rain/features/weather/presentation/widgets/now.dart';
import 'package:rain/features/weather/presentation/widgets/sunset_sunrise.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_card.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_card_list.dart';
import 'package:rain/features/weather/presentation/widgets/air_quality/air_quality_card.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_charts_card.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_container.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:rain/features/weather/presentation/widgets/weather_detail_view.dart';

void main() {
  late TestBootstrapContext ctx;
  late SavedPlace card;

  setUp(() async {
    ctx = await createTestBootstrap();
    card = completeSavedPlace();
  });

  double req(double? v) => v!;

  tearDown(() async {});

  testWidgets('Now renders compact layout by default', (tester) async {
    await pumpRainWidget(
      tester,
      Now(
        time: card.time!.first,
        weather: card.weathercode!.first,
        degree: card.temperature2M!.first,
        feels: req(card.apparentTemperature!.first),
        timeDay: card.sunrise!.first,
        timeNight: card.sunset!.first,
        tempMax: req(card.temperature2MMax!.first),
        tempMin: req(card.temperature2MMin!.first),
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(Card), findsOneWidget);
  });

  testWidgets('Now shows last updated when timestamp is set', (tester) async {
    await pumpRainWidget(
      tester,
      Now(
        time: card.time!.first,
        weather: card.weathercode!.first,
        degree: card.temperature2M!.first,
        feels: req(card.apparentTemperature!.first),
        timeDay: card.sunrise!.first,
        timeNight: card.sunset!.first,
        tempMax: req(card.temperature2MMax!.first),
        tempMin: req(card.temperature2MMin!.first),
        updatedAt: DateTime(2026, 6, 9, 14, 30),
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.textContaining('Updated:'), findsOneWidget);
    expect(find.textContaining('14:30'), findsOneWidget);
  });

  testWidgets('Now renders large layout when enabled', (tester) async {
    ctx.bootstrap.settings.largeElement = true;

    await pumpRainWidget(
      tester,
      Now(
        time: card.time!.first,
        weather: card.weathercode!.first,
        degree: card.temperature2M!.first,
        feels: req(card.apparentTemperature!.first),
        timeDay: card.sunrise!.first,
        timeNight: card.sunset!.first,
        tempMax: req(card.temperature2MMax!.first),
        tempMin: req(card.temperature2MMin!.first),
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(Card), findsNothing);
  });

  testWidgets('Hourly renders time column', (tester) async {
    await pumpRainWidget(
      tester,
      Hourly(
        time: card.time!.first,
        weather: card.weathercode!.first,
        degree: card.temperature2M!.first,
        timeDay: card.sunrise!.first,
        timeNight: card.sunset!.first,
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(Column), findsWidgets);
  });

  testWidgets('SunsetSunrise renders card', (tester) async {
    await pumpRainWidget(
      tester,
      SunsetSunrise(
        timeSunrise: card.sunrise!.first,
        timeSunset: card.sunset!.first,
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(Card), findsOneWidget);
  });

  testWidgets('DescWeather toggles description on tap', (tester) async {
    await pumpRainWidget(
      tester,
      const DescWeather(
        imageName: 'assets/icons/icon.png',
        value: '50%',
        desc: 'Humidity',
      ),
      bootstrap: ctx.bootstrap,
    );

    await tester.tap(find.byType(GestureDetector));
    await tester.pump();
    expect(find.text('Humidity'), findsOneWidget);
  });

  testWidgets('DescContainer renders expandable section', (tester) async {
    await pumpRainWidget(
      tester,
      const DescContainer(
        humidity: 50,
        wind: 5,
        initiallyExpanded: true,
        title: 'Hourly variables',
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.text('Hourly variables'), findsOneWidget);
  });

  testWidgets('DailyCardList renders forecast rows', (tester) async {
    await pumpRainWidget(
      tester,
      DailyCardList(weatherData: card),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(DailyCard), findsWidgets);
  });

  testWidgets('DailyContainer renders preview and more button', (tester) async {
    final weekly = weeklySavedPlace();
    await pumpRainWidget(
      tester,
      DailyContainer(
        weatherData: weekly,
        dayIndex: 0,
        hourIndex: 0,
        onTap: () {},
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(InkWell), findsWidgets);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
  });

  testWidgets('DailyContainer preview count follows viewport', (tester) async {
    final weekly = weeklySavedPlace();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRainWidget(
      tester,
      DailyContainer(
        weatherData: weekly,
        dayIndex: 0,
        hourIndex: 0,
        onTap: () {},
      ),
      bootstrap: ctx.bootstrap,
    );

    // 5 day rows + more-info footer.
    expect(find.byType(InkWell), findsNWidgets(6));

    tester.view.physicalSize = const Size(768, 1024);
    await pumpRainWidget(
      tester,
      DailyContainer(
        weatherData: weekly,
        dayIndex: 0,
        hourIndex: 0,
        onTap: () {},
      ),
      bootstrap: ctx.bootstrap,
    );

    // 7 day rows + more-info footer.
    expect(find.byType(InkWell), findsNWidgets(8));
  });

  testWidgets('WeatherDetailView renders main sections', (tester) async {
    final weekly = weeklySavedPlace();
    final scrollController = ItemScrollController();
    await pumpRainWidget(
      tester,
      WeatherDetailView(
        weatherCard: weekly,
        hourIndex: 0,
        dayIndex: 0,
        aqiStandard: 'european',
        itemScrollController: scrollController,
        onHourSelected: (_, _) {},
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(Now), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(DailyContainer),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(DailyContainer), findsOneWidget);
  });

  testWidgets('WeatherDetailView splits columns on tablet', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final weekly = weeklySavedPlace();
    final scrollController = ItemScrollController();
    await pumpRainWidget(
      tester,
      WeatherDetailView(
        weatherCard: weekly,
        hourIndex: 0,
        dayIndex: 0,
        aqiStandard: 'european',
        itemScrollController: scrollController,
        onHourSelected: (_, _) {},
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(Now), findsOneWidget);
    expect(find.byType(DailyContainer), findsOneWidget);
    expect(find.byType(AirQualityCard), findsOneWidget);
    // Split: left Now…Sun→AQI→Variables | right Daily+Charts.
    final now = tester.getTopLeft(find.byType(Now));
    final daily = tester.getTopLeft(find.byType(DailyContainer));
    final aqi = tester.getTopLeft(find.byType(AirQualityCard));
    expect(daily.dx, greaterThan(now.dx + 100));
    expect(aqi.dx, lessThan(daily.dx - 50));

    expect(find.byType(DescContainer), findsOneWidget);
    expect(find.byType(HourlyChartsCard), findsOneWidget);
    expect(find.byType(SunsetSunrise), findsOneWidget);
    final sun = tester.getTopLeft(find.byType(SunsetSunrise));
    final variables = tester.getTopLeft(find.byType(DescContainer));
    final charts = tester.getTopLeft(find.byType(HourlyChartsCard));
    expect(variables.dx, lessThan(daily.dx - 50));
    expect(aqi.dy, greaterThan(sun.dy));
    expect(variables.dy, greaterThan(aqi.dy));
    expect(variables.dy - sun.dy, lessThan(400));
    expect(charts.dx, greaterThan(variables.dx + 100));
  });

  testWidgets('WeatherDetailView hides AQI card without data', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final weekly = weeklySavedPlace().copyWith(
      europeanAqi: null,
      usAqi: null,
      pm25: null,
      pm10: null,
      ozone: null,
      co: null,
      no2: null,
      so2: null,
    );
    final scrollController = ItemScrollController();
    await pumpRainWidget(
      tester,
      WeatherDetailView(
        weatherCard: weekly,
        hourIndex: 0,
        dayIndex: 0,
        aqiStandard: 'european',
        itemScrollController: scrollController,
        onHourSelected: (_, _) {},
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.textContaining('Air quality'), findsNothing);
    expect(find.text('—'), findsNothing);
    expect(find.byType(DailyContainer), findsOneWidget);
  });
}
