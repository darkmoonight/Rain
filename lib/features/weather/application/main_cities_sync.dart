import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/core/navigation/app_router.dart';
import 'package:rain/core/settings/clock_skew_persistence.dart';
import 'package:rain/core/settings/settings_persistence.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';

/// Syncs main weather cache and the cities list without circular notifier imports.
class MainCitiesSync {
  MainCitiesSync(this._ref);

  final Ref _ref;

  /// Promotes [place] to main cache, disables GPS, refreshes UI/widgets.
  Future<void> promotePlaceToMain(SavedPlace place) async {
    if (_ref.read(settingsProvider).location) {
      await persistSettings(_ref, (s) => s.copyWith(location: false));
      if (!_ref.mounted) return;
    }

    final forecast = place.toForecast();
    final location = GeoPlace(
      lat: place.lat,
      lon: place.lon,
      city: place.city,
      district: place.district,
    );
    await _ref.read(weatherRepositoryProvider).writeCache(forecast, location);
    if (!_ref.mounted) return;
    await persistClockSkew(_ref, place.clockSkewSeconds ?? 0);
    if (!_ref.mounted) return;
    await syncBootstrapLocationCache(_ref, location);
    refreshAppRouterFromRef(_ref);
    if (_ref.read(mainWeatherNotifierProvider.exists)) {
      await _ref
          .read(mainWeatherNotifierProvider.notifier)
          .readCache(rescheduleNotifications: true);
      if (!_ref.mounted) return;
    }
    await _ref.read(widgetSettingsServiceProvider).refreshWidgets();
  }

  /// Upserts cities list-top from main forecast data.
  Future<void> upsertCitiesFromMain({
    WeatherForecast? forecast,
    GeoPlace? location,
    bool disableGps = false,
    bool createIfMissing = true,
  }) => _ref
      .read(citiesNotifierProvider.notifier)
      .upsertDefaultFromMain(
        forecast: forecast,
        location: location,
        disableGps: disableGps,
        createIfMissing: createIfMissing,
      );

  /// After GPS write to main: upsert cities (create only if list empty).
  Future<void> syncCitiesAfterGpsWrite({
    required WeatherForecast forecast,
    required GeoPlace location,
    required bool createCitiesCard,
  }) async {
    final citiesNotifier = _ref.read(citiesNotifierProvider.notifier);
    await citiesNotifier.loadFromCache();
    if (!_ref.mounted) return;
    final allowCreate =
        createCitiesCard && _ref.read(citiesNotifierProvider).cards.isEmpty;
    await citiesNotifier.upsertDefaultFromMain(
      forecast: forecast,
      location: location,
      createIfMissing: allowCreate,
    );
  }

  /// Sets main location from search/geo. Returns false if the fetch fails.
  Future<bool> setMainLocation({
    required double latitude,
    required double longitude,
    required String district,
    required String city,
  }) async {
    if (!GeoCoordinates.isValid(latitude, longitude)) return false;
    final main = _ref.read(mainWeatherNotifierProvider.notifier);
    final saved = await main.getLocation(latitude, longitude, district, city);
    if (!_ref.mounted || !saved) return false;
    await upsertCitiesFromMain(disableGps: true);
    return true;
  }
}

final mainCitiesSyncProvider = Provider<MainCitiesSync>(
  (ref) => MainCitiesSync(ref),
);
