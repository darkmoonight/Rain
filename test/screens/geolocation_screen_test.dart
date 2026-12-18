import '../helpers/fake_services.dart';

import '../helpers/fixtures.dart';
import '../helpers/isar_test_helper.dart';
import '../helpers/test_bootstrap.dart';
import '../helpers/widget_test_harness.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/navigation/app_router.dart';
import 'package:rain/core/navigation/app_routes.dart';
import 'package:rain/core/widgets/text_form.dart';
import 'package:rain/features/geolocation/presentation/geolocation_screen.dart';
import 'package:rain/features/weather/application/main_cities_sync.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';

Future<void> _enterGeolocationField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final field = find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(MyTextForm)),
    matching: find.byType(TextFormField),
  );
  await tester.enterText(field, value);
  await tester.pump();
}

Future<void> _expandEditDetails(WidgetTester tester) async {
  if (find.text('Latitude').evaluate().isEmpty) {
    await tester.tap(find.text('Edit details'));
    await tester.pumpAndSettle();
  }
}

Future<void> _fillGeolocationForm(WidgetTester tester) async {
  await _expandEditDetails(tester);
  await _enterGeolocationField(tester, 'Latitude', '55.75');
  await _enterGeolocationField(tester, 'Longitude', '37.62');
  await _enterGeolocationField(tester, 'City', 'Moscow');
  await _enterGeolocationField(tester, 'District', 'Moscow Oblast');
}

Future<void> _tapDone(WidgetTester tester) async {
  final done = find.text('Done');
  await tester.ensureVisible(done);
  await tester.pumpAndSettle();
  await tester.tap(done);
  await tester.pump();
}

List geolocationTestOverrides() => [
  locationServiceProvider.overrideWithValue(FakeLocationService()),
  weatherRemoteDatasourceProvider.overrideWithValue(
    createFakeWeatherRemoteDatasource(),
  ),
  notificationServiceProvider.overrideWithValue(FakeNotificationService()),
  homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
  mainWeatherNotifierProvider.overrideWith(
    _GeolocationSubmitMainWeatherNotifier.new,
  ),
  mainCitiesSyncProvider.overrideWith((ref) => _StubMainCitiesSync(ref)),
];

void main() {
  late TestBootstrapContext ctx;

  setUp(() async {
    ctx = await createTestBootstrap();
    setTestConnectivity(true);
    await seedWeatherForecast(ctx.isarContext.isar);
  });

  group('SelectGeolocation', () {
    testWidgets('start flow renders location form', (tester) async {
      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(SelectGeolocation), findsOneWidget);
    });

    testWidgets('edit flow renders without start flag', (tester) async {
      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: false),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(SelectGeolocation), findsOneWidget);
    });

    testWidgets('shows map and confirm card chrome', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      // Tall portrait: all fields shown immediately (no Edit accordion).
      expect(find.text('Edit details'), findsNothing);
      expect(find.text('Latitude'), findsOneWidget);
      expect(find.text('City'), findsOneWidget);
      expect(find.byType(IconButton), findsWidgets);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('phone layout uses map with bottom confirm card', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(IconButton), findsWidgets);
      expect(find.text('Done'), findsOneWidget);
      expect(find.byType(MarkerLayer), findsNothing);

      final mapTop = tester.getTopLeft(find.byType(FlutterMap)).dy;
      final doneTop = tester.getTopLeft(find.text('Done')).dy;
      expect(doneTop, greaterThan(mapTop));
    });

    testWidgets('tablet overlay shows all fields with capped chrome', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Edit details'), findsNothing);
      expect(find.text('Latitude'), findsOneWidget);
      expect(find.text('City'), findsOneWidget);
      expect(tester.getTopLeft(find.byType(FlutterMap)).dx, lessThan(20));

      final buttonSize = tester.getSize(find.byType(FilledButton));
      expect(buttonSize.width, lessThanOrEqualTo(520));
      final buttonBottom = tester.getBottomLeft(find.byType(FilledButton)).dy;
      expect(buttonBottom, lessThanOrEqualTo(tester.view.physicalSize.height));
      expect(buttonBottom, greaterThan(tester.view.physicalSize.height - 80));
    });

    testWidgets('portrait tall shows all fields and Done on screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      expect(find.text('Latitude'), findsOneWidget);
      expect(find.text('Longitude'), findsOneWidget);
      expect(find.text('City'), findsOneWidget);
      expect(find.text('District'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);

      final screenHeight = tester.view.physicalSize.height;
      final doneRect = tester.getRect(find.byType(FilledButton));
      expect(doneRect.bottom, lessThanOrEqualTo(screenHeight));
      expect(doneRect.top, greaterThan(screenHeight * 0.5));
    });

    testWidgets('landscape expand keeps sticky Done over full-bleed map', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      expect(find.text('Edit details'), findsOneWidget);
      await tester.ensureVisible(find.text('Edit details'));
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();

      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Latitude'), findsOneWidget);
      expect(tester.getTopLeft(find.byType(FlutterMap)).dx, lessThan(20));
      expect(tester.getSize(find.byType(FlutterMap)).width, greaterThan(700));

      final screenHeight = tester.view.physicalSize.height;
      final doneRect = tester.getRect(find.byType(FilledButton));
      expect(doneRect.bottom, lessThanOrEqualTo(screenHeight));
    });

    testWidgets('edit details reveals place fields and marker updates', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(MarkerLayer), findsNothing);
      expect(find.text('Latitude'), findsOneWidget);
      expect(find.text('City'), findsOneWidget);

      await _enterGeolocationField(tester, 'Latitude', '55.75');
      await _enterGeolocationField(tester, 'Longitude', '37.62');
      await tester.pump();

      expect(find.byType(MarkerLayer), findsOneWidget);
    });

    testWidgets('city search shows autocomplete suggestions', (tester) async {
      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      final searchField = find
          .descendant(
            of: find.byType(SelectGeolocation),
            matching: find.byType(EditableText),
          )
          .first;

      await tester.enterText(searchField, 'Moscow');
      await tester.pump();
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      expect(find.textContaining('Moscow'), findsWidgets);
    });

    testWidgets('exposes GPS location button', (tester) async {
      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(IconButton), findsWidgets);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('filled location form has no validation errors', (
      tester,
    ) async {
      await pumpRainWidget(
        tester,
        const SelectGeolocation(isStart: true),
        bootstrap: ctx.bootstrap,
        overrides: geolocationTestOverrides(),
      );
      await tester.pump();

      await _fillGeolocationForm(tester);
      await _tapDone(tester);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Please enter a value'), findsNothing);
      expect(find.text('Please enter the name'), findsNothing);
    });

    testWidgets('start flow submit navigates to home', (tester) async {
      final router = GoRouter(
        initialLocation: AppRoutes.geolocationStart,
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) =>
                const Scaffold(body: Text('home-landing')),
          ),
          GoRoute(
            path: AppRoutes.geolocation,
            builder: (context, state) {
              final isStart = state.uri.queryParameters['start'] == 'true';
              return SelectGeolocation(isStart: isStart);
            },
          ),
        ],
      );

      await pumpRainRouter(
        tester,
        bootstrap: ctx.bootstrap,
        router: router,
        overrides: geolocationTestOverrides(),
      );
      await tester.pump();

      await _fillGeolocationForm(tester);
      await _tapDone(tester);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (find.text('home-landing').evaluate().isNotEmpty) break;
      }

      expect(find.text('home-landing'), findsOneWidget);
      expect(router.state.uri.path, AppRoutes.home);
    });

    testWidgets('edit flow submit returns to previous page', (tester) async {
      await pumpRainRouter(
        tester,
        bootstrap: ctx.bootstrap,
        router: GoRouter(
          initialLocation: AppRoutes.home,
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => context.pushRouteUp(
                      const SelectGeolocation(isStart: false),
                    ),
                    child: const Text('Edit location'),
                  ),
                ),
              ),
            ),
          ],
        ),
        overrides: geolocationTestOverrides(),
      );
      await tester.pump();

      await tester.tap(find.text('Edit location'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(SelectGeolocation), findsOneWidget);

      await _expandEditDetails(tester);
      await _enterGeolocationField(tester, 'Latitude', '52.52');
      await _enterGeolocationField(tester, 'Longitude', '13.41');
      await _enterGeolocationField(tester, 'City', 'Berlin');
      await _enterGeolocationField(tester, 'District', 'Berlin');

      await _tapDone(tester);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (find.text('Edit location').evaluate().isNotEmpty) break;
      }

      expect(find.text('Edit location'), findsOneWidget);
    });
  });
}

class _GeolocationSubmitMainWeatherNotifier extends MainWeatherNotifier {
  @override
  MainWeatherState build() =>
      MainWeatherState(isLoading: false, location: sampleGeoPlace());

  @override
  Future<void> deleteAll(bool changeCity) async {}

  @override
  Future<bool> getLocation(
    double latitude,
    double longitude,
    String district,
    String locality, {
    bool showLoading = true,
  }) async => true;
}

class _StubMainCitiesSync extends MainCitiesSync {
  _StubMainCitiesSync(super.ref);

  @override
  Future<bool> setMainLocation({
    required double latitude,
    required double longitude,
    required String district,
    required String city,
  }) async => true;
}
