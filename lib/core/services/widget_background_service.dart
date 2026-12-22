import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/bootstrap/app_bootstrap.dart';
import 'package:rain/core/bootstrap/background_bootstrap.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/network/rain_dio.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:isar_community/isar.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/migrations/isar_schemas.dart';
import 'package:rain/core/services/background_refresh_log.dart';
import 'package:rain/core/services/notification_isar_bridge.dart';
import 'package:rain/core/utils/error_sanitizer.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/i18n/locale_utils.dart';
import 'package:rain/i18n/strings.g.dart';
import 'package:rain/data/datasources/weather_local_datasource.dart';
import 'package:rain/data/datasources/weather_remote_datasource.dart';
import 'package:rain/data/repositories/location_cache_repository.dart';
import 'package:rain/data/repositories/settings_repository.dart';
import 'package:rain/data/repositories/weather_repository.dart';
import 'package:rain/domain/repositories/cities_repository.dart';
import 'package:rain/domain/repositories/settings_repository.dart';
import 'package:rain/domain/repositories/weather_repository.dart';
import 'package:rain/domain/services/weather_card_validator.dart';
import 'package:workmanager/workmanager.dart';

const _widgetUpdateTaskName = 'widgetUpdate';

Future<void> registerWidgetBackgroundTask() async {
  if (!Platform.isAndroid) return;
  await Workmanager().registerPeriodicTask(
    _widgetUpdateTaskName,
    'widgetBackgroundUpdate',
    frequency: AppConstants.workManagerMinInterval,
    initialDelay: const Duration(minutes: 1),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );
}

/// Re-registers the periodic task if an app update or OEM clear dropped it.
Future<void> ensureWidgetBackgroundTaskScheduled() async {
  if (!Platform.isAndroid) return;
  final scheduled = await Workmanager().isScheduledByUniqueName(
    _widgetUpdateTaskName,
  );
  if (!scheduled) {
    await registerWidgetBackgroundTask();
  }
}

void registerWidgetBootUpdateTask() {
  if (!Platform.isAndroid) return;
  Workmanager().registerOneOffTask(
    'widgetBootUpdate',
    'widgetBackgroundUpdate',
    existingWorkPolicy: ExistingWorkPolicy.replace,
  );
}

/// Probe failure is treated as offline.
Future<bool> hasBackgroundInternetAccess() async {
  try {
    return await InternetConnection().hasInternetAccess;
  } catch (e, st) {
    logBackgroundError('hasBackgroundInternetAccess', e, st);
    return false;
  }
}

Future<void> refreshMainWeatherIfStale(Isar isar) async {
  await refreshMainWeatherIfStaleWith(
    weatherRepo: IsarWeatherRepository(
      WeatherRemoteDatasource(dio: createRainDio()),
      WeatherLocalDatasource(isar),
    ),
    settingsRepo: IsarSettingsRepository(isar),
  );
}

Future<void> refreshMainWeatherIfStaleWith({
  required WeatherRepository weatherRepo,
  required SettingsRepository settingsRepo,
}) async {
  final cached = await weatherRepo.readCache();
  final location = cached.location;
  if (location?.lat == null || location?.lon == null) return;

  final staleAfter = DateTime.now().subtract(
    AppConstants.widgetRefreshInterval,
  );
  if (!await weatherRepo.isCacheExpired(staleAfter)) return;
  if (!await hasBackgroundInternetAccess()) return;

  final weather = await weatherRepo.fetchWeather(location!.lat!, location.lon!);
  final latest = await weatherRepo.readCache();
  final current = latest.location;
  if (current == null ||
      !GeoCoordinates.same(
        current.lat,
        current.lon,
        location.lat,
        location.lon,
      )) {
    return;
  }
  await weatherRepo.writeCache(weather, current);
  if (weather.clockSkewSeconds != null) {
    await settingsRepo.persistClockSkew(weather.clockSkewSeconds!);
  }
}

Future<void> refreshWidgetPlaceIfStaleWith({
  required SettingsRepository settingsRepo,
  required CitiesRepository cities,
}) async {
  final settings = await settingsRepo.getSettings();
  final placeId = settings.widgetPlaceId;
  if (placeId == null) return;

  final place = await cities.getById(placeId);
  if (place == null || place.lat == null || place.lon == null) return;

  final staleAfter = DateTime.now().subtract(
    AppConstants.widgetRefreshInterval,
  );
  if (!WeatherCardValidator.isExpired(place, staleAfter)) return;
  if (!await hasBackgroundInternetAccess()) return;

  final updated = await cities.fetchCard(
    place.lat!,
    place.lon!,
    place.city ?? '',
    place.district ?? '',
  );
  await cities.updateCard(place.mergeForecast(updated));
}

/// Loads the persisted language so background formatting matches the UI locale.
Future<void> _applyBackgroundLocale(Isar isar) async {
  try {
    final settings = await IsarSettingsRepository(isar).getSettings();
    final appLocale = settings.language != null
        ? appLocaleFromLanguageCode(settings.language)
        : AppLocale.enUs;
    await applyAppLocale(
      appLocale,
      onFormattingError: (e, st) =>
          logBackgroundError('ensureDateFormatting', e, st),
    );
  } catch (e, st) {
    logBackgroundError('applyBackgroundLocale', e, st);
  }
}

/// Updates widgets from disk, then the persistent notification and forecast alarms.
///
/// When [fetchIfStale] is false, skips the network refresh and uses the disk cache.
Future<bool> runWidgetBackgroundRefresh(
  Future<bool> Function(ProviderContainer container) updateWidgets, {
  Future<void> Function(ProviderContainer container)? refreshStaleWeather,
  bool fetchIfStale = true,
}) async {
  Isar? isar;
  ProviderContainer? container;
  var ownsIsar = false;
  var widgetUpdated = false;
  var notificationUpdated = false;
  String? failureError;

  try {
    await prepareBackgroundIsolate();

    isar = Isar.getInstance();
    if (isar == null || !isar.isOpen) {
      isar = await openRainIsar();
      ownsIsar = true;
    }

    await _applyBackgroundLocale(isar);

    final settingsRepo = IsarSettingsRepository(isar);
    final locationRepo = IsarLocationCacheRepository(isar);
    container = ProviderContainer(
      overrides: [
        isarProvider.overrideWithValue(isar),
        bootstrapProvider.overrideWithValue(
          AppBootstrap(
            isar: isar,
            settings: await settingsRepo.getSettings(),
            locationCache: await locationRepo.read(),
          ),
        ),
      ],
    );

    if (fetchIfStale) {
      try {
        await (refreshStaleWeather ??
            ((c) => refreshMainWeatherIfStaleWith(
              weatherRepo: c.read(weatherRepositoryProvider),
              settingsRepo: c.read(settingsRepositoryProvider),
            )))(container);
      } catch (e, st) {
        logBackgroundError('refreshMainWeatherIfStale', e, st);
        failureError ??= sanitizeErrorCode(e);
      }

      try {
        await refreshWidgetPlaceIfStaleWith(
          settingsRepo: container.read(settingsRepositoryProvider),
          cities: container.read(citiesRepositoryProvider),
        );
      } catch (e, st) {
        logBackgroundError('refreshWidgetPlaceIfStale', e, st);
        failureError ??= sanitizeErrorCode(e);
      }
    }

    try {
      widgetUpdated = await updateWidgets(container);
    } catch (e, st) {
      logBackgroundError('updateWidgets', e, st);
      failureError ??= sanitizeErrorCode(e);
    }

    try {
      await updatePersistentNotificationFromRepositories(
        settingsRepository: container.read(settingsRepositoryProvider),
        weatherRepository: container.read(weatherRepositoryProvider),
        locationCacheRepository: container.read(
          locationCacheRepositoryProvider,
        ),
        notifications: container.read(notificationServiceProvider),
      );
      notificationUpdated = true;
    } catch (e, st) {
      logBackgroundError('updatePersistentNotificationFromRepositories', e, st);
      failureError ??= sanitizeErrorCode(e);
    }

    try {
      await replenishForecastNotificationsFromRepositories(
        settingsRepository: container.read(settingsRepositoryProvider),
        weatherRepository: container.read(weatherRepositoryProvider),
        locationCacheRepository: container.read(
          locationCacheRepositoryProvider,
        ),
        notifications: container.read(notificationServiceProvider),
      );
    } catch (e, st) {
      logBackgroundError(
        'replenishForecastNotificationsFromRepositories',
        e,
        st,
      );
      failureError ??= sanitizeErrorCode(e);
    }

    final success = widgetUpdated || notificationUpdated;
    await recordBackgroundRefreshResult(success: success, error: failureError);
    return success;
  } catch (e, st) {
    logBackgroundError('runWidgetBackgroundRefresh', e, st);
    await recordBackgroundRefreshResult(
      success: false,
      error: sanitizeErrorCode(e),
    );
    return false;
  } finally {
    container?.dispose();
    if (ownsIsar) {
      await isar?.close();
    }
  }
}
