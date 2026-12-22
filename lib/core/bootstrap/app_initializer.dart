import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:rain/core/bootstrap/background_bootstrap.dart';
import 'package:rain/core/bootstrap/timezone_bootstrap.dart';
import 'package:home_widget/home_widget.dart';
import 'package:isar_community/isar.dart';
import 'package:rain/core/bootstrap/app_bootstrap.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rain/data/migrations/cities_main_backfill_migration.dart';
import 'package:rain/data/migrations/isar_schemas.dart';
import 'package:rain/data/migrations/notification_channel_migration.dart';
import 'package:rain/data/migrations/weather_cache_migration.dart';
import 'package:rain/data/migrations/widget_appearance_migration.dart';
import 'package:rain/data/migrations/widget_color_migration.dart';
import 'package:rain/core/config/app_config.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/i18n/locale_utils.dart';
import 'package:rain/core/services/home_widget_service.dart';
import 'package:rain/core/services/widget_background_service.dart';
import 'package:rain/core/theme/app_font.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/device_info.dart';
import 'package:rain/core/utils/fire_and_forget.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/device_feature_info.dart';
import 'package:workmanager/workmanager.dart';

class AppInitializer {
  static Future<AppBootstrap> initialize() async {
    await initializeAppTimeZone();
    final bootstrap = await _initializeIsar();
    await _ignoreFailure(
      'AppInitializer.notifications',
      initializeNotificationsPlugin,
    );
    if (Platform.isAndroid) {
      await _ignoreFailure(
        'AppInitializer.displayMode',
        _setOptimalDisplayMode,
      );
      fireAndForget(
        Workmanager().initialize(callbackDispatcher),
        'AppInitializer.workmanager',
      );
      await _ignoreFailure(
        'AppInitializer.widgetSchedule',
        ensureWidgetBackgroundTaskScheduled,
      );
      try {
        registerWidgetBootUpdateTask();
      } catch (e, st) {
        debugLogError('AppInitializer.widgetBoot', e, st);
      }
      fireAndForget(
        Future.microtask(
          () => HomeWidgetService.updateFromDisk(fetchIfStale: false),
        ),
        'AppInitializer.widgetUpdate',
      );
    }
    if (Platform.isIOS) {
      fireAndForget(
        HomeWidget.setAppGroupId(appGroupId),
        'AppInitializer.appGroup',
      );
    }
    await _ignoreFailure('AppInitializer.device', DeviceFeature().init);
    if (Platform.isAndroid &&
        AppFont.resolve(bootstrap.settings.appFont) == AppFont.system) {
      await _ignoreFailure(
        'AppInitializer.systemFont',
        AppFont.ensureSystemFontLoaded,
      );
    }
    return bootstrap.copyWith(
      device: DeviceFeatureInfo(
        edgeToEdgeAvailable: DeviceFeature().isEdgeToEdgeAvailable(),
      ),
    );
  }

  static Future<AppBootstrap> _initializeIsar() async {
    final directory = (await getApplicationSupportDirectory()).path;
    final isar = await openRainIsar(directory: directory);

    var settings = await isar.settings.where().findFirst() ?? Settings();
    var locationCache =
        await isar.locationCaches.where().findFirst() ?? LocationCache();

    final seeded = seedDefaultSettings(
      settings,
      PlatformDispatcher.instance.locale,
    );
    final migrated = await performWeatherCacheMigrationIfNeeded(isar, settings);
    final widgetColorsMigrated = await migrateWidgetThemeColorsIfNeeded(
      isar,
      settings,
    );
    var widgetAppearanceMigrated = await migrateWidgetAppearanceIfNeeded(
      isar,
      settings,
    );
    widgetAppearanceMigrated =
        await resetLegacyWidgetPaddingIfNeeded(isar, settings, directory) ||
        widgetAppearanceMigrated;
    final channelMigration = await performNotificationChannelMigrationIfNeeded(
      isar,
      settings,
    );
    final citiesBackfilled = await performCitiesMainBackfillIfNeeded(
      isar,
      settings,
      directory: directory,
    );
    if (seeded &&
        !migrated &&
        !widgetColorsMigrated &&
        !widgetAppearanceMigrated &&
        !channelMigration.migrated &&
        !citiesBackfilled) {
      await isar.writeTxn(() => isar.settings.put(settings));
    }

    final appLocale = appLocaleFromLanguageCode(settings.language);
    await applyAppLocale(appLocale);

    return AppBootstrap(
      isar: isar,
      settings: DomainMapper.settingsToDomain(settings),
      locationCache: DomainMapper.placeToDomain(locationCache),
      rescheduleForecastNotifications: channelMigration.reschedule,
    );
  }

  static Future<void> _setOptimalDisplayMode() async {
    final supported = await FlutterDisplayMode.supported;
    final active = await FlutterDisplayMode.active;
    final sameResolution =
        supported
            .where((m) => m.width == active.width && m.height == active.height)
            .toList()
          ..sort((a, b) => b.refreshRate.compareTo(a.refreshRate));
    final mostOptimalMode = sameResolution.isNotEmpty
        ? sameResolution.first
        : active;
    await FlutterDisplayMode.setPreferredMode(mostOptimalMode);
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    return HomeWidgetService.updateFromDisk();
  });
}

/// Logs failures without aborting boot.
Future<void> _ignoreFailure(
  String context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (e, st) {
    debugLogError(context, e, st);
  }
}

@visibleForTesting
bool seedDefaultSettings(Settings settings, Locale deviceLocale) {
  var changed = false;

  if (settings.language == null) {
    settings.language =
        '${deviceLocale.languageCode}_${deviceLocale.countryCode}';
    changed = true;
  }

  if (settings.theme == null) {
    settings.theme = 'system';
    changed = true;
  }

  if (settings.timeRange == null) {
    settings.timeRange = AppConstants.defaultNotificationIntervalHours;
    changed = true;
  }

  return changed;
}
