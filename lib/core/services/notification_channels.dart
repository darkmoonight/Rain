import 'package:rain/i18n/tr.dart';

/// Android notification channel ids, legacy ids, and localized display strings.
///
/// Channel *ids* are stable API contracts. Names/descriptions are localized via
/// slang when LocaleSettings is ready; English constants remain as fallbacks
/// (Android locks channel metadata after first create until the id changes).
class NotificationChannels {
  NotificationChannels._();

  static const forecastChannelId = 'RainForecastSilent';
  static const forecastChannelNameEn = 'Rain Forecast';
  static const forecastChannelDescriptionEn =
      'Weather forecast alerts without sound';

  /// Ultra-legacy pre-split silent channel; deleted on init/migration.
  static const legacyForecastChannelId = 'Rain';

  /// Ultra-legacy pre-split sound channel; deleted on init/migration.
  static const legacyPreSplitSoundChannelId = 'RainSound';

  /// Pre-schema-v2 sound channel; deleted on migration (Android locks channel sound).
  static const legacyForecastSoundChannelId = 'RainForecastSound';

  /// Schema-v2 sound channel; deleted on migration to v3.
  static const legacyForecastSoundChannelIdV2 = 'RainForecastSoundV2';

  /// Primary schema-v3 sound channel (explicit default notification URI).
  static const forecastSoundChannelIdPrimary = 'RainForecastSoundV3';

  /// Fallback if [forecastSoundChannelIdPrimary] is created without sound on OEM.
  static const forecastSoundChannelIdFallback = 'RainForecastSoundV3b';

  /// Active sound channel id for scheduling (may switch to fallback after verify).
  static String _activeForecastSoundChannelId = forecastSoundChannelIdPrimary;

  /// Channel id used when scheduling sounding forecast alerts.
  static String get forecastSoundChannelId => _activeForecastSoundChannelId;

  /// Sets the runtime sound channel after create/verify (main or background isolate).
  static void setActiveForecastSoundChannelId(String channelId) {
    _activeForecastSoundChannelId = channelId;
  }

  /// Resets runtime sound channel to the primary id (tests / isolate reset).
  static void resetActiveForecastSoundChannelId() {
    _activeForecastSoundChannelId = forecastSoundChannelIdPrimary;
  }

  /// All known sound channel ids (current + legacy) for shade cleanup.
  static const forecastSoundChannelIds = {
    legacyPreSplitSoundChannelId,
    legacyForecastSoundChannelId,
    legacyForecastSoundChannelIdV2,
    forecastSoundChannelIdPrimary,
    forecastSoundChannelIdFallback,
  };

  /// Default system notification sound URI for Android channel create/details.
  static const defaultNotificationSoundUri =
      'content://settings/system/notification_sound';

  static const forecastSoundChannelNameEn = 'Rain Forecast (sound)';
  static const forecastSoundChannelDescriptionEn =
      'Weather forecast alerts with sound';
  static const persistentChannelId = 'RainPersistent';
  static const persistentChannelNameEn = 'Rain Current';
  static const persistentChannelDescriptionEn =
      'Current weather in the status bar';

  static const persistentNotificationId = 1;

  /// Localized silent forecast channel name (falls back to English).
  static String get forecastChannelName =>
      _localized('notificationChannelForecast', forecastChannelNameEn);

  static String get forecastChannelDescription => _localized(
    'notificationChannelForecastDesc',
    forecastChannelDescriptionEn,
  );

  static String get forecastSoundChannelName => _localized(
    'notificationChannelForecastSound',
    forecastSoundChannelNameEn,
  );

  static String get forecastSoundChannelDescription => _localized(
    'notificationChannelForecastSoundDesc',
    forecastSoundChannelDescriptionEn,
  );

  static String get persistentChannelName =>
      _localized('notificationChannelPersistent', persistentChannelNameEn);

  static String get persistentChannelDescription => _localized(
    'notificationChannelPersistentDesc',
    persistentChannelDescriptionEn,
  );

  static String _localized(String key, String fallback) {
    try {
      final value = key.tr;
      if (value.isEmpty || value == key) return fallback;
      return value;
    } catch (_) {
      return fallback;
    }
  }
}
