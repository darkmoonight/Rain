import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/settings/app_settings_notifier.dart';
import 'package:rain/core/services/location_permission_failure.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';

/// Outcome of a geolocation request from [LocationController].
sealed class LocationResult {
  const LocationResult();
}

/// Device location services are turned off.
class LocationServiceDisabled extends LocationResult {
  const LocationServiceDisabled();
}

/// The user denied location permission.
class LocationPermissionDenied extends LocationResult {
  const LocationPermissionDenied({
    required this.deniedForever,
    this.messageKey,
  });

  final bool deniedForever;
  final String? messageKey;
}

/// GPS resolved a place, possibly after reverse geocoding.
class LocationPlace extends LocationResult {
  const LocationPlace({
    required this.lat,
    required this.lon,
    required this.city,
    required this.district,
  });

  final double lat;
  final double lon;
  final String city;
  final String district;
}

/// Foreground GPS refresh of the main weather location (in-app, location on).
class LocationMainRefreshed extends LocationResult {
  const LocationMainRefreshed();
}

/// Location lookup failed for a reason other than permission or services.
class LocationLookupFailed extends LocationResult {
  const LocationLookupFailed();
}

/// Provides [LocationController].
final locationControllerProvider =
    NotifierProvider<LocationController, LocationResult?>(
      LocationController.new,
    );

/// Resolves GPS / permission outcomes for the geolocation screen.
class LocationController extends Notifier<LocationResult?> {
  @override
  LocationResult? build() => null;

  /// Requests the current place, or reports why it could not be obtained.
  Future<LocationResult> locate({
    required bool isStart,
    required bool refreshMainWhenEnabled,
  }) async {
    try {
      final serviceEnabled = await ref
          .read(locationServiceProvider)
          .isServiceEnabled()
          .timeout(const Duration(seconds: 5));
      if (!ref.mounted) return const LocationLookupFailed();
      if (!serviceEnabled) {
        state = const LocationServiceDisabled();
        return state!;
      }
      if (refreshMainWhenEnabled &&
          ref.read(settingsProvider).location &&
          !isStart) {
        await ref
            .read(mainWeatherNotifierProvider.notifier)
            .getCurrentLocation(forceLoading: true);
        if (!ref.mounted) return const LocationLookupFailed();
        state = const LocationMainRefreshed();
        return state!;
      }
      final place = await ref
          .read(locationServiceProvider)
          .getCurrentPlace(
            resolveLabels: (lat, lon) => ref
                .read(mainWeatherNotifierProvider.notifier)
                .reverseGeocode(
                  lat,
                  lon,
                  languageCode: ref.read(localeProvider).languageCode,
                ),
          );
      if (!ref.mounted) return const LocationLookupFailed();
      if (place == null) {
        state = const LocationLookupFailed();
        return state!;
      }
      state = LocationPlace(
        lat: place.lat,
        lon: place.lon,
        city: place.city,
        district: place.district,
      );
      return state!;
    } on LocationPermissionFailure catch (e) {
      state = LocationPermissionDenied(
        deniedForever: e.deniedForever,
        messageKey: e.messageKey,
      );
      return state!;
    } catch (e, st) {
      debugLogError('LocationController.locate', e, st);
      state = const LocationLookupFailed();
      return state!;
    }
  }
}
