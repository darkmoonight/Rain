import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/navigation/app_router.dart';
import 'package:rain/core/settings/clock_skew_persistence.dart';
import 'package:rain/core/settings/settings_persistence.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';

/// Coordinates main-weather cache and the cities list without circular notifier
/// imports. Cities and main weather both call this instead of each other.
class MainCitiesSync {
  MainCitiesSync(this._ref);

  final Ref _ref;

  /// Writes [place] into main weather + location cache, turns GPS off, refreshes
  /// main UI when already mounted, and refreshes home widgets.
  Future<void> promotePlaceToMain(SavedPlace place) async {
    if (_ref.read(settingsProvider).location) {
      await persistSettings(_ref, (s) => s.copyWith(location: false));
      if (!_ref.mounted) return;
    }

    final forecast = DomainMapper.forecastFromSavedPlace(place);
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
    syncBootstrapLocationCache(_ref, location);
    refreshAppRouterFromRef(_ref);
    if (_ref.read(mainWeatherNotifierProvider.exists)) {
      await _ref
          .read(mainWeatherNotifierProvider.notifier)
          .readCache(rescheduleNotifications: true);
      if (!_ref.mounted) return;
    }
    await _ref.read(widgetSettingsServiceProvider).refreshWidgets();
  }

  /// Upserts the cities list-top card from main forecast data.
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

  /// After a GPS write to main: load cities, then upsert (create only if empty).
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

  /// Manual city pick from home search or geolocation: set main, then upsert
  /// cities list-top and disable GPS.
  Future<void> setMainLocation({
    required double latitude,
    required double longitude,
    required String district,
    required String city,
  }) async {
    final main = _ref.read(mainWeatherNotifierProvider.notifier);
    await main.deleteAll(true);
    if (!_ref.mounted) return;
    await main.getLocation(latitude, longitude, district, city);
    if (!_ref.mounted) return;
    await upsertCitiesFromMain(disableGps: true);
  }
}

/// Provides [MainCitiesSync] for UI and notifiers.
final mainCitiesSyncProvider = Provider<MainCitiesSync>(
  (ref) => MainCitiesSync(ref),
);
