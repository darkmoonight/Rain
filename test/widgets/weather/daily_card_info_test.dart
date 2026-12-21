import 'package:material_ui/material_ui.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_bootstrap.dart';
import '../../helpers/widget_test_harness.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/features/weather/presentation/widgets/air_quality/air_quality_card.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_charts_card.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_card_info.dart';
import 'package:rain/features/weather/presentation/widgets/astro_card.dart';
import 'package:rain/features/weather/presentation/widgets/moon_card.dart';
import 'package:rain/features/weather/presentation/widgets/now.dart';

void main() {
  late TestBootstrapContext ctx;

  setUp(() async {
    ctx = await createTestBootstrap();
  });

  testWidgets('DailyCardInfo renders paged daily detail', (tester) async {
    await pumpRainWidget(
      tester,
      DailyCardInfo(weatherData: dailyDetailSavedPlace(), index: 0),
      bootstrap: ctx.bootstrap,
    );
    await tester.pump();

    expect(find.byType(DailyCardInfo), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('DailyCardInfo stays single column on phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRainWidget(
      tester,
      DailyCardInfo(weatherData: dailyDetailSavedPlace(), index: 0),
      bootstrap: ctx.bootstrap,
    );
    await tester.pump();

    expect(find.byType(Now), findsOneWidget);
    expect(find.byType(AstroCard), findsOneWidget);

    final now = tester.getTopLeft(find.byType(Now));
    final astro = tester.getTopLeft(find.byType(AstroCard));
    expect(astro.dy, greaterThan(now.dy + 50));
    expect((astro.dx - now.dx).abs(), lessThan(40));
  });

  testWidgets('DailyCardInfo splits columns on tablet', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRainWidget(
      tester,
      DailyCardInfo(weatherData: dailyDetailSavedPlace(), index: 0),
      bootstrap: ctx.bootstrap,
    );
    await tester.pump();

    expect(find.byType(Now), findsOneWidget);
    expect(find.byType(AstroCard), findsOneWidget);
    expect(find.byType(HourlyChartsCard), findsOneWidget);

    final now = tester.getTopLeft(find.byType(Now));
    final charts = tester.getTopLeft(find.byType(HourlyChartsCard));
    final astro = tester.getTopLeft(find.byType(AstroCard));
    expect(charts.dx, greaterThan(now.dx + 100));
    expect(astro.dx, lessThan(charts.dx - 50));

    if (find.byType(AirQualityCard).evaluate().isNotEmpty) {
      final aqi = tester.getTopLeft(find.byType(AirQualityCard));
      expect(aqi.dx, lessThan(charts.dx - 50));
      expect(aqi.dy, greaterThan(astro.dy));
    }
  });

  testWidgets('back button closes daily detail without error', (tester) async {
    await pumpRainRouter(
      tester,
      bootstrap: ctx.bootstrap,
      router: GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => NavigationHelper.toDownToUp(
                    context,
                    () => DailyCardInfo(
                      weatherData: dailyDetailSavedPlace(),
                      index: 0,
                    ),
                  ),
                  child: const Text('Open daily'),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    await tester.tap(find.text('Open daily'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(DailyCardInfo), findsOneWidget);

    await tester.tap(find.byIcon(IconsaxPlusLinear.arrow_left_3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('Open daily'), findsOneWidget);
  });

  testWidgets('DailyCardInfo tolerates a short moonrise list', (tester) async {
    final place = dailyDetailSavedPlace().copyWith(moonrise: const ['21:10']);

    await pumpRainWidget(
      tester,
      DailyCardInfo(weatherData: place, index: 1),
      bootstrap: ctx.bootstrap,
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(DailyCardInfo), findsOneWidget);
    expect(find.byType(AstroCard), findsOneWidget);
    expect(find.byType(MoonCard), findsOneWidget);
  });
}
