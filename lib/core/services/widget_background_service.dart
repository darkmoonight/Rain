import 'dart:io';

import 'package:rain/core/bootstrap/background_bootstrap.dart';
import 'package:rain/core/settings/clock_skew_persistence.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:isar_community/isar.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/database/isar_schemas.dart';
import 'package:rain/core/services/background_refresh_log.dart';
import 'package:rain/core/services/notification_isar_bridge.dart';
import 'package:rain/core/utils/error_sanitizer.dart';
import 'package:rain/i18n/locale_utils.dart';
import 'package:rain/i18n/strings.g.dart';
import 'package:rain/data/datasources/weather_local_datasource.dart';
import 'package:rain/data/datasources/weather_remote_datasource.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/data/repositories/weather_repository.dart';
import 'package:rain/features/cities/domain/weather_card_validator.dart';
import 'package:workmanager/workmanager.dart';

const _widgetUpdateTaskName = 'widgetUpdate';

/// Registers the Android periodic task that refreshes home screen widgets.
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

/// Ensures the periodic widget task is scheduled after app updates or OEM clears.
Future<void> ensureWidgetBackgroundTaskScheduled() async {
  if (!Platform.isAndroid) return;
  final scheduled = await Workmanager().isScheduledByUniqueName(
    _widgetUpdateTaskName,
  );
  if (!scheduled) {
    await registerWidgetBackgroundTask();
  }
}

/// Schedules a one-off widget refresh on the next app launch.
void registerWidgetBootUpdateTask() {
  if (!Platform.isAndroid) return;
  Workmanager().registerOneOffTask(
    'widgetBootUpdate',
    'widgetBackgroundUpdate',
    existingWorkPolicy: ExistingWorkPolicy.replace,
  );
}

/// Returns true when the device appears to have internet access.
Future<bool> hasBackgroundInternetAccess() async {
  try {
    return await InternetConnection().hasInternetAccess;
  } catch (e, st) {
    logBackgroundError('hasBackgroundInternetAccess', e, st);
    return false;
  }
}

/// Refreshes the main forecast when the cache is older than the widget interval.
///
/// Exported for unit tests; used by [runWidgetBackgroundRefresh].
Future<void> refreshMainWeatherIfStale(Isar isar) async {
  final local = WeatherLocalDatasource(isar);
  final location = await local.getLocation();
  if (location?.lat == null || location?.lon == null) return;

  final staleAfter = AppConstants.weatherCacheExpiryThreshold();
  if (!await local.isMainWeatherExpired(staleAfter)) return;
  if (!await hasBackgroundInternetAccess()) return;

  final repo = IsarWeatherRepository(WeatherRemoteDatasource(), local);
  final weather = await repo.fetchWeather(location!.lat!, location.lon!);
  await repo.writeCache(weather, DomainMapper.placeToDomain(location));
  if (weather.clockSkewSeconds != null) {
    await persistClockSkewInIsar(isar, weather.clockSkewSeconds!);
  }
}

/// Refreshes the saved city selected for home widgets when its cache is stale.
Future<void> refreshWidgetPlaceIfStale(Isar isar) async {
  final settings = await isar.settings.where().findFirst();
  final placeId = settings?.widgetPlaceId;
  if (placeId == null) return;

  final card = await isar.weatherCards.get(placeId);
  if (card == null || card.lat == null || card.lon == null) return;

  final staleAfter = AppConstants.weatherCacheExpiryThreshold();
  final place = DomainMapper.cardToDomain(card);
  if (!WeatherCardValidator.isExpired(place, staleAfter)) return;
  if (!await hasBackgroundInternetAccess()) return;

  final remote = WeatherRemoteDatasource();
  final updated = await remote.fetchWeatherCard(
    card.lat!,
    card.lon!,
    card.city ?? '',
    card.district ?? '',
  );
  final merged = DomainMapper.mergeSavedPlaceForecast(
    place,
    DomainMapper.cardToDomain(updated),
  );
  final existing = await isar.weatherCards.get(placeId);
  final toSave = DomainMapper.cardToIsar(merged, existing: existing);
  await isar.writeTxn(() => isar.weatherCards.put(toSave));
}

/// Applies the stored UI locale before formatting weather in a background isolate.
Future<void> _applyBackgroundLocale(Isar isar) async {
  try {
    final settings = await isar.settings.where().findFirst();
    final appLocale = settings?.language != null
        ? appLocaleFromLanguageCode(settings!.language)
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

/// Fetches stale main weather when online, then pushes widget data from disk.
///
/// Also refreshes the persistent notification and top-up forecast alarms when
/// Same side effects as a foreground resume with a fresh cache (via
/// [MainWeatherNotifier._syncForegroundSideEffects], not this entry point).
Future<bool> runWidgetBackgroundRefresh(
  Future<bool> Function(Isar isar) updateWidgets, {
  Future<void> Function(Isar isar)? refreshStaleWeather,
}) async {
  Isar? isar;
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

    try {
      await (refreshStaleWeather ?? refreshMainWeatherIfStale)(isar);
    } catch (e, st) {
      logBackgroundError('refreshMainWeatherIfStale', e, st);
      failureError ??= sanitizeErrorCode(e);
    }

    try {
      await refreshWidgetPlaceIfStale(isar);
    } catch (e, st) {
      logBackgroundError('refreshWidgetPlaceIfStale', e, st);
      failureError ??= sanitizeErrorCode(e);
    }

    try {
      widgetUpdated = await updateWidgets(isar);
    } catch (e, st) {
      logBackgroundError('updateWidgets', e, st);
      failureError ??= sanitizeErrorCode(e);
    }

    try {
      await updatePersistentNotificationFromIsar(isar);
      notificationUpdated = true;
    } catch (e, st) {
      logBackgroundError('updatePersistentNotificationFromIsar', e, st);
      failureError ??= sanitizeErrorCode(e);
    }

    try {
      await replenishForecastNotificationsFromIsar(isar);
    } catch (e, st) {
      logBackgroundError('replenishForecastNotificationsFromIsar', e, st);
      failureError ??= sanitizeErrorCode(e);
    }

    final success = widgetUpdated || notificationUpdated;
    await recordBackgroundRefreshResult(
      success: success,
      error: success ? null : failureError,
    );
    return success;
  } catch (e, st) {
    logBackgroundError('runWidgetBackgroundRefresh', e, st);
    await recordBackgroundRefreshResult(
      success: false,
      error: sanitizeErrorCode(e),
    );
    return false;
  } finally {
    if (ownsIsar) {
      await isar?.close();
    }
  }
}
