import 'package:material_ui/material_ui.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_bootstrap.dart';
import '../../helpers/widget_test_harness.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_card.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_card_list.dart';

void main() {
  late TestBootstrapContext ctx;

  setUp(() async {
    ctx = await createTestBootstrap();
  });

  testWidgets('DailyCardList renders daily rows', (tester) async {
    await pumpRainWidget(
      tester,
      DailyCardList(weatherData: weeklySavedPlace()),
      bootstrap: ctx.bootstrap,
    );
    await tester.pump();

    expect(find.byType(DailyCardList), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('DailyCardList cards are nearly full width on phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRainWidget(
      tester,
      DailyCardList(weatherData: weeklySavedPlace()),
      bootstrap: ctx.bootstrap,
    );
    await tester.pump();

    expect(find.byType(DailyCard), findsWidgets);
    final cardWidth = tester.getSize(find.byType(DailyCard).first).width;
    expect(cardWidth, greaterThan(300));
    expect(cardWidth, lessThanOrEqualTo(390));
  });

  testWidgets('DailyCardList caps content width on tablet', (tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRainWidget(
      tester,
      DailyCardList(weatherData: weeklySavedPlace()),
      bootstrap: ctx.bootstrap,
    );
    await tester.pump();

    expect(find.byType(ResponsiveCenter), findsOneWidget);
    expect(find.byType(DailyCard), findsWidgets);
    final cardWidth = tester.getSize(find.byType(DailyCard).first).width;
    expect(cardWidth, lessThanOrEqualTo(840));
  });
}
