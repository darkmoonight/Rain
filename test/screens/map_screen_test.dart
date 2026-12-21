import '../helpers/fake_notifiers.dart';
import '../helpers/fixtures.dart';
import '../helpers/test_bootstrap.dart';
import '../helpers/widget_test_harness.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/core/widgets/city_search_field.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/map/presentation/map_screen.dart';

List _mapOverrides({List<SavedPlace>? cards}) => [
  mainWeatherNotifierProvider.overrideWith(LoadedMainWeatherNotifier.new),
  citiesNotifierProvider.overrideWith(
    cards == null
        ? IdleCitiesNotifier.new
        : () => CitiesWithCardsNotifier(cards),
  ),
  weatherRemoteDatasourceProvider.overrideWithValue(
    createFakeWeatherRemoteDatasource(),
  ),
];

void main() {
  late TestBootstrapContext ctx;

  setUp(() async {
    ctx = await createTestBootstrap();
  });

  testWidgets('MapPage renders flutter map scaffold', (tester) async {
    await pumpRainWidget(
      tester,
      const SizedBox(height: 500, width: 500, child: MapPage()),
      bootstrap: ctx.bootstrap,
      overrides: _mapOverrides(),
    );
    await tester.pump();

    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets('builds map with seeded city notifier', (tester) async {
    await pumpRainWidget(
      tester,
      const SizedBox(height: 500, width: 500, child: MapPage()),
      bootstrap: ctx.bootstrap,
      overrides: _mapOverrides(cards: [completeSavedPlace()]),
    );
    await tester.pump();

    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets('map markers lay out without rendering exceptions', (
    tester,
  ) async {
    await pumpRainWidget(
      tester,
      const SizedBox(height: 500, width: 500, child: MapPage()),
      bootstrap: ctx.bootstrap,
      overrides: _mapOverrides(cards: [completeSavedPlace()]),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('search chrome is nearly full width on phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRainWidget(
      tester,
      const SizedBox(width: 390, height: 844, child: MapPage()),
      bootstrap: ctx.bootstrap,
      overrides: _mapOverrides(),
    );
    await tester.pump();

    expect(find.byType(CitySearchField), findsOneWidget);
    final searchWidth = tester.getSize(find.byType(CitySearchField)).width;
    expect(searchWidth, greaterThan(300));
    expect(searchWidth, lessThanOrEqualTo(390));
    expect(find.byIcon(IconsaxPlusLinear.location), findsOneWidget);
  });

  testWidgets('search chrome is capped on tablet', (tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRainWidget(
      tester,
      const SizedBox(width: 768, height: 1024, child: MapPage()),
      bootstrap: ctx.bootstrap,
      overrides: _mapOverrides(),
    );
    await tester.pump();

    expect(find.byType(CitySearchField), findsOneWidget);
    final searchWidth = tester.getSize(find.byType(CitySearchField)).width;
    expect(searchWidth, lessThanOrEqualTo(520));
    expect(find.byIcon(IconsaxPlusLinear.location), findsOneWidget);
  });
}
