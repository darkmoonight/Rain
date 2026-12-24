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
import 'package:rain/domain/entities/radar.dart';
import 'package:rain/features/map/application/radar_overlay_notifier.dart';
import 'package:rain/features/map/application/radar_overlay_state.dart';
import 'package:rain/features/cities/presentation/widgets/weather_card_tile.dart';
import 'package:rain/features/map/presentation/map_screen.dart';
import 'package:rain/features/map/presentation/widgets/map_markers.dart';
import 'package:rain/features/map/presentation/widgets/radar_frame_scrubber.dart';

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

class _RadarScrubberNotifier extends RadarOverlayNotifier {
  @override
  RadarOverlayState build() => const RadarOverlayState(
    enabled: true,
    host: 'https://tile.librewxr.net',
    frames: [
      LibreWxrRadarFrame(time: 1000, path: '/v2/radar/1000'),
      LibreWxrRadarFrame(time: 2000, path: '/v2/radar/2000'),
    ],
  );

  @override
  void resume() {}

  @override
  void pause() {}
}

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

  Future<({Rect scrubber, Rect fab})> pumpRadarMap(
    WidgetTester tester, {
    required Size size,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRainWidget(
      tester,
      SizedBox(width: size.width, height: size.height, child: const MapPage()),
      bootstrap: ctx.bootstrap,
      overrides: [
        ..._mapOverrides(),
        radarOverlayProvider.overrideWith(_RadarScrubberNotifier.new),
      ],
    );
    await tester.pump();

    return (
      scrubber: tester.getRect(find.byType(RadarFrameScrubber)),
      fab: tester.getRect(
        find.ancestor(
          of: find.byIcon(IconsaxPlusLinear.menu),
          matching: find.byType(FloatingActionButton),
        ),
      ),
    );
  }

  testWidgets('phone keeps wide search and lifts the menu above the scrubber', (
    tester,
  ) async {
    const size = Size(390, 844);
    final (:scrubber, :fab) = await pumpRadarMap(tester, size: size);
    final searchWidth = tester.getSize(find.byType(CitySearchField)).width;
    expect(searchWidth, greaterThan(300));
    expect(searchWidth, lessThanOrEqualTo(size.width));
    expect(fab.overlaps(scrubber), isFalse);
    expect(fab.bottom, lessThanOrEqualTo(scrubber.top));
    expect(scrubber.top - fab.bottom, inInclusiveRange(8, 20));
  });

  testWidgets('tablet caps search and radar chrome at 520', (tester) async {
    final (:scrubber, :fab) = await pumpRadarMap(
      tester,
      size: const Size(768, 1024),
    );
    expect(
      tester.getSize(find.byType(CitySearchField)).width,
      lessThanOrEqualTo(520),
    );
    expect(scrubber.width, lessThanOrEqualTo(520));
    expect(fab.overlaps(scrubber), isFalse);
  });

  testWidgets(
    'landscape caps search and radar chrome and keeps the menu down',
    (tester) async {
      const size = Size(1280, 800);
      final (:scrubber, :fab) = await pumpRadarMap(tester, size: size);
      expect(
        tester.getSize(find.byType(CitySearchField)).width,
        lessThanOrEqualTo(520),
      );
      expect(scrubber.width, lessThanOrEqualTo(520));
      expect(fab.overlaps(scrubber), isFalse);
      expect(fab.left, greaterThanOrEqualTo(scrubber.right));
      expect(fab.bottom, closeTo(size.height - 16, 1));
    },
  );

  testWidgets('landscape caps the selected place card at 520', (tester) async {
    const size = Size(1280, 800);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRainWidget(
      tester,
      const SizedBox(width: 1280, height: 800, child: MapPage()),
      bootstrap: ctx.bootstrap,
      overrides: [
        mainWeatherNotifierProvider.overrideWith(EmptyMainWeatherNotifier.new),
        citiesNotifierProvider.overrideWith(
          () => CitiesWithCardsNotifier([completeSavedPlace()]),
        ),
        weatherRemoteDatasourceProvider.overrideWithValue(
          createFakeWeatherRemoteDatasource(),
        ),
      ],
    );
    await tester.pump();

    final markerLabel = find.descendant(
      of: find.byType(MapWeatherMarkers),
      matching: find.text('20.0°C'),
    );
    expect(markerLabel, findsOneWidget);
    await tester.tap(markerLabel);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(WeatherCardTile), findsOneWidget);
    expect(
      tester.getSize(find.byType(WeatherCardTile)).width,
      lessThanOrEqualTo(520),
    );
  });
}
