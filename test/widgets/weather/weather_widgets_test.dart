import '../../helpers/fixtures.dart';
import '../../helpers/test_bootstrap.dart';
import '../../helpers/widget_test_harness.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/unit_format.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/weather/presentation/widgets/desc/desc.dart';
import 'package:rain/features/weather/presentation/widgets/desc/desc_container.dart';
import 'package:rain/features/weather/presentation/widgets/hourly.dart';
import 'package:rain/features/weather/presentation/widgets/hourly_strip.dart';
import 'package:rain/features/weather/presentation/widgets/now.dart';
import 'package:rain/features/weather/presentation/widgets/astro_card.dart';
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
    await ctx.patchSettings((s) => s.copyWith(largeElement: true));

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
        statusData: StatusData(
          settings: const AppSettings(),
          locale: const Locale('en'),
          units: UnitFormat.fromSettings(const AppSettings()),
        ),
        statusWeather: StatusWeather(),
        locale: const Locale('en'),
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(Column), findsWidgets);
  });

  testWidgets('Hourly strip fits large text scale', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpRainWidget(
      tester,
      HourlyStripCard(
        child: Hourly(
          time: card.time!.first,
          weather: card.weathercode!.first,
          degree: card.temperature2M!.first,
          timeDay: card.sunrise!.first,
          timeNight: card.sunset!.first,
          statusData: StatusData(
            settings: const AppSettings(),
            locale: const Locale('ar'),
            units: UnitFormat.fromSettings(const AppSettings()),
          ),
          statusWeather: StatusWeather(),
          locale: const Locale('ar'),
        ),
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(HourlyStripCard)).height,
      greaterThan(135),
    );
  });

  testWidgets('AstroCard renders sun and moon in one card', (tester) async {
    await pumpRainWidget(
      tester,
      AstroCard(
        timeSunrise: card.sunrise!.first,
        timeSunset: card.sunset!.first,
        moonrise: '21:10',
        moonset: '05:40',
        moonPhase: 0.5,
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
    expect(find.text('Moon'), findsOneWidget);
    expect(find.text('Sunrise'), findsOneWidget);
    expect(find.text('Sunset'), findsOneWidget);
    expect(find.text('Moonrise'), findsNothing);
    expect(find.text('Moonset'), findsNothing);
    expect(find.textContaining('Day length'), findsOneWidget);
    expect(find.textContaining('Full moon'), findsNothing);
    expect(find.byType(Divider), findsOneWidget);

    final sunrise = tester.getTopLeft(find.text('Sunrise'));
    final sunset = tester.getTopLeft(find.text('Sunset'));
    expect(sunset.dx, greaterThan(sunrise.dx));
    expect((sunset.dy - sunrise.dy).abs(), lessThan(8));

    await tester.tap(find.text('Moon'));
    await tester.pumpAndSettle();

    expect(find.text('Moonrise'), findsOneWidget);
    expect(find.text('Moonset'), findsOneWidget);
    expect(find.text('Sunrise'), findsNothing);
    expect(find.textContaining('Full moon'), findsOneWidget);
    expect(find.textContaining('Day length'), findsNothing);
    expect(
      find.byWidgetPredicate((widget) => _usesAsset(widget, 'moonrise.png')),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate((widget) => _usesAsset(widget, 'moonset.png')),
      findsOneWidget,
    );
  });

  testWidgets('AstroCard hides the moon section without moon data', (
    tester,
  ) async {
    await pumpRainWidget(
      tester,
      AstroCard(
        timeSunrise: card.sunrise!.first,
        timeSunset: card.sunset!.first,
      ),
      bootstrap: ctx.bootstrap,
    );

    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Sunrise'), findsOneWidget);
    expect(find.text('Sunset'), findsOneWidget);
    expect(find.text('Sun'), findsNothing);
    expect(find.text('Moon'), findsNothing);
    expect(find.text('Moonrise'), findsNothing);
    expect(find.textContaining('Day length'), findsOneWidget);
    expect(find.textContaining('Full moon'), findsNothing);
    expect(find.byType(Divider), findsOneWidget);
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

  testWidgets('DailyContainer shows a week of preview rows', (tester) async {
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
    expect(find.byType(AstroCard), findsOneWidget);
    final astro = tester.getTopLeft(find.byType(AstroCard));
    final astroBottom = tester.getBottomLeft(find.byType(AstroCard)).dy;
    final variables = tester.getTopLeft(find.byType(DescContainer));
    final charts = tester.getTopLeft(find.byType(HourlyChartsCard));
    expect(variables.dx, lessThan(daily.dx - 50));
    expect(aqi.dy, greaterThan(astro.dy));
    expect(variables.dy, greaterThan(aqi.dy));
    expect(variables.dy - astroBottom, lessThan(400));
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

bool _usesAsset(Widget widget, String fileName) {
  if (widget is! Image) return false;
  final image = widget.image;
  final AssetImage? asset = switch (image) {
    AssetImage value => value,
    ResizeImage(:final imageProvider) when imageProvider is AssetImage =>
      imageProvider,
    _ => null,
  };
  return asset?.assetName.endsWith(fileName) ?? false;
}
