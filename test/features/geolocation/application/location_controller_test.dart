import '../../../helpers/fake_services.dart';
import '../../../helpers/test_bootstrap.dart';
import '../../../helpers/test_helpers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/services/location_permission_failure.dart';
import 'package:rain/core/services/location_service.dart';
import 'package:rain/features/geolocation/application/location_controller.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';

class _EmptyLocationService extends LocationService {
  @override
  Future<bool> isServiceEnabled() async => true;

  @override
  Future<({double lat, double lon, String city, String district})?>
  getCurrentPlace({
    Future<({String city, String district})?> Function(double lat, double lon)?
    resolveLabels,
  }) async => null;
}

class _DeniedLocationService extends LocationService {
  _DeniedLocationService({this.deniedForever = false});

  final bool deniedForever;

  @override
  Future<bool> isServiceEnabled() async => true;

  @override
  Future<({double lat, double lon, String city, String district})?>
  getCurrentPlace({
    Future<({String city, String district})?> Function(double lat, double lon)?
    resolveLabels,
  }) async {
    throw LocationPermissionFailure(deniedForever: deniedForever);
  }
}

class _RefreshMainWeatherNotifier extends MainWeatherNotifier {
  var refreshCalls = 0;

  @override
  MainWeatherState build() => MainWeatherState(isLoading: false);

  @override
  Future<void> getCurrentLocation({
    bool showLoading = true,
    bool forceLoading = false,
  }) async {
    refreshCalls++;
  }
}

void main() {
  setUpAll(initTestEnvironment);

  Future<ProviderContainer> containerFor({
    required LocationService location,
    List extraOverrides = const [],
  }) async {
    final ctx = await createTestBootstrap();
    final container = createTestContainer(
      bootstrap: ctx.bootstrap,
      overrides: [
        locationServiceProvider.overrideWithValue(location),
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('reports disabled location services', () async {
    final container = await containerFor(
      location: FakeLocationService(serviceEnabled: false),
    );

    final result = await container
        .read(locationControllerProvider.notifier)
        .locate(isStart: true, refreshMainWhenEnabled: false);

    expect(result, isA<LocationServiceDisabled>());
  });

  test('returns a resolved place from GPS', () async {
    final container = await containerFor(location: FakeLocationService());

    final result = await container
        .read(locationControllerProvider.notifier)
        .locate(isStart: true, refreshMainWhenEnabled: false);

    expect(result, isA<LocationPlace>());
    final place = result as LocationPlace;
    expect(place.city, 'Moscow');
    expect(place.lat, 55.75);
  });

  test('maps permission denial to LocationPermissionDenied', () async {
    final container = await containerFor(
      location: _DeniedLocationService(deniedForever: true),
    );

    final result = await container
        .read(locationControllerProvider.notifier)
        .locate(isStart: true, refreshMainWhenEnabled: false);

    expect(result, isA<LocationPermissionDenied>());
    final denied = result as LocationPermissionDenied;
    expect(denied.deniedForever, isTrue);
    expect(denied.messageKey, 'location_permission_denied_forever');
  });

  test('reports lookup failure when GPS returns no place', () async {
    final container = await containerFor(location: _EmptyLocationService());

    final result = await container
        .read(locationControllerProvider.notifier)
        .locate(isStart: true, refreshMainWhenEnabled: false);

    expect(result, isA<LocationLookupFailed>());
  });

  test(
    'refreshes the main location when location is already enabled',
    () async {
      final ctx = await createTestBootstrap();
      await ctx.patchSettings((s) => s.copyWith(location: true));
      final notifier = _RefreshMainWeatherNotifier();
      final container = createTestContainer(
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          mainWeatherNotifierProvider.overrideWith(() => notifier),
        ],
      );
      addTearDown(container.dispose);

      final result = await container
          .read(locationControllerProvider.notifier)
          .locate(isStart: false, refreshMainWhenEnabled: true);

      expect(result, isA<LocationMainRefreshed>());
      expect(notifier.refreshCalls, 1);
    },
  );
}
