import 'dart:async';

import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rain/core/di/core_providers.dart';
import 'package:rain/core/services/asset_cache_service.dart';
import 'package:rain/core/services/home_widget_service.dart';
import 'package:rain/core/services/location_service.dart';
import 'package:rain/core/services/notification_service.dart';
import 'package:rain/core/services/widget_settings_service.dart';
import 'package:rain/core/settings/settings_notifier.dart';
import 'package:rain/core/settings/app_settings_notifier.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/core/weather/unit_format.dart';
import 'package:rain/core/utils/fire_and_forget.dart';
import 'package:rain/core/widgets/map_tiles.dart';
import 'package:rain/core/weather/weather_icon_theme.dart';
import 'package:rain/data/datasources/librewxr_remote_datasource.dart';
import 'package:rain/data/datasources/weather_local_datasource.dart';
import 'package:rain/data/datasources/weather_remote_datasource.dart';
import 'package:rain/data/repositories/cities_repository.dart';
import 'package:rain/data/repositories/librewxr_radar_repository.dart';
import 'package:rain/data/repositories/weather_repository.dart';
import 'package:rain/domain/entities/app_settings.dart';
import 'package:rain/domain/entities/geo_place.dart';
import 'package:rain/domain/repositories/cities_repository.dart';
import 'package:rain/domain/repositories/radar_repository.dart';
import 'package:rain/domain/repositories/weather_repository.dart';

export 'package:rain/core/di/core_providers.dart';
export 'package:rain/core/settings/settings_notifier.dart'
    show SettingsNotifier, settingsProvider;

final appVersionProvider = FutureProvider<String>((ref) async {
  final packageInfo = await PackageInfo.fromPlatform();
  return packageInfo.version;
});

final weatherIconAssetRootProvider = Provider<String>((ref) {
  return WeatherIconTheme.assetRoot(
    ref.watch(settingsProvider.select((s) => s.weatherIconTheme)),
  );
});

final statusWeatherProvider = Provider<StatusWeather>((ref) {
  return StatusWeather(assetRoot: ref.watch(weatherIconAssetRootProvider));
});

final unitFormatProvider = Provider<UnitFormat>((ref) {
  final units = ref.watch(
    settingsProvider.select(
      (s) => (
        degrees: s.degrees,
        roundDegree: s.roundDegree,
        timeformat: s.timeformat,
        largeElement: s.largeElement,
      ),
    ),
  );
  return UnitFormat(
    degrees: units.degrees,
    roundDegree: units.roundDegree,
    timeformat: units.timeformat,
    largeElement: units.largeElement,
  );
});

final statusDataProvider = Provider<StatusData>((ref) {
  final display = ref.watch(
    settingsProvider.select(
      (s) => (
        measurements: s.measurements,
        degrees: s.degrees,
        wind: s.wind,
        pressure: s.pressure,
        timeformat: s.timeformat,
        roundDegree: s.roundDegree,
        largeElement: s.largeElement,
      ),
    ),
  );
  final settings = AppSettings(
    measurements: display.measurements,
    degrees: display.degrees,
    wind: display.wind,
    pressure: display.pressure,
    timeformat: display.timeformat,
    roundDegree: display.roundDegree,
    largeElement: display.largeElement,
  );
  return StatusData(
    settings: settings,
    locale: ref.watch(localeProvider),
    units: ref.watch(unitFormatProvider),
  );
});

final locationCacheProvider = NotifierProvider<LocationCacheNotifier, GeoPlace>(
  LocationCacheNotifier.new,
);

class LocationCacheNotifier extends Notifier<GeoPlace> {
  @override
  GeoPlace build() => ref.watch(bootstrapProvider).locationCache;

  Future<void> save(GeoPlace place) async {
    await ref.read(locationCacheRepositoryProvider).save(place);
    if (!ref.mounted) return;
    state = place;
  }
}

Future<void> syncBootstrapLocationCache(Ref ref, GeoPlace source) {
  return ref.read(locationCacheProvider.notifier).save(source);
}

final assetCacheServiceProvider = Provider<AssetCacheService>(
  (ref) => AssetCacheService(),
);

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(
    ref.watch(assetCacheServiceProvider),
    notificationsEnabled: () =>
        ref.mounted && ref.read(settingsProvider).notifications,
  );
});

final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) {
  return HomeWidgetService(
    ref.watch(assetCacheServiceProvider),
    weatherRepository: ref.watch(weatherRepositoryProvider),
    citiesRepository: ref.watch(citiesRepositoryProvider),
    locationCacheRepository: ref.watch(locationCacheRepositoryProvider),
  );
});

final widgetSettingsServiceProvider = Provider<WidgetSettingsService>(
  (ref) => WidgetSettingsService(ref),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

final weatherRemoteDatasourceProvider = Provider<WeatherRemoteDatasource>(
  (ref) => WeatherRemoteDatasource(dio: ref.watch(dioProvider)),
);

/// Opened once and closed with the container.
final mapTileCachesProvider =
    FutureProvider<({CacheStore map, CacheStore radar})>((ref) async {
      final map = await openMapTilesCacheStore();
      final radar = await openRadarTilesCacheStore();
      ref.onDispose(() {
        fireAndForget(map.close(), 'mapTileCaches.map');
        fireAndForget(radar.close(), 'mapTileCaches.radar');
      });
      return (map: map, radar: radar);
    });

final libreWxrRemoteDatasourceProvider = Provider<LibreWxrRemoteDatasource>(
  (ref) => LibreWxrRemoteDatasource(dio: ref.watch(dioProvider)),
);

final radarRepositoryProvider = Provider<RadarRepository>((ref) {
  return LibreWxrRadarRepository(ref.watch(libreWxrRemoteDatasourceProvider));
});

final weatherLocalDatasourceProvider = Provider<WeatherLocalDatasource>(
  (ref) => WeatherLocalDatasource(ref.watch(isarProvider)),
);

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return IsarWeatherRepository(
    ref.watch(weatherRemoteDatasourceProvider),
    ref.watch(weatherLocalDatasourceProvider),
  );
});

final citiesRepositoryProvider = Provider<CitiesRepository>((ref) {
  return IsarCitiesRepository(
    ref.watch(isarProvider),
    ref.watch(weatherRemoteDatasourceProvider),
  );
});
