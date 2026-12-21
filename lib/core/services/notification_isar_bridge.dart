import 'package:rain/core/services/notification_service.dart';
import 'package:rain/core/settings/app_settings_state.dart';
import 'package:rain/domain/repositories/location_cache_repository.dart';
import 'package:rain/domain/repositories/settings_repository.dart';
import 'package:rain/domain/repositories/weather_repository.dart';

/// Updates the persistent notification from repository snapshots.
Future<void> updatePersistentNotificationFromRepositories({
  required SettingsRepository settingsRepository,
  required WeatherRepository weatherRepository,
  required LocationCacheRepository locationCacheRepository,
  required NotificationService notifications,
}) async {
  final settings = await settingsRepository.getSettings();
  if (!settings.persistentNotification) return;
  final cached = await weatherRepository.readCache();
  final cache = cached.weather;
  if (cache == null) return;
  final location = cached.location ?? await locationCacheRepository.read();

  await notifications.updatePersistentNotification(
    cache: cache,
    settings: settings,
    cityLabel: location.displayLabel,
  );
}

/// Top-up forecast alarms from repository snapshots.
Future<void> replenishForecastNotificationsFromRepositories({
  required SettingsRepository settingsRepository,
  required WeatherRepository weatherRepository,
  required LocationCacheRepository locationCacheRepository,
  required NotificationService notifications,
}) async {
  final settings = await settingsRepository.getSettings();
  if (!settings.notifications) return;
  final cached = await weatherRepository.readCache();
  final cache = cached.weather;
  if (cache == null) return;
  final location = cached.location ?? await locationCacheRepository.read();

  await notifications.ensureForecastNotificationsScheduled(
    cache: cache,
    settings: settings,
    appSettings: AppSettingsState.fromAppSettings(settings),
    cityLabel: location.displayLabel,
  );
}
