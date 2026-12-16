import 'package:rain/i18n/tr.dart';

/// Android notification channel ids and localized names.
///
/// Ids are stable; names fall back to English. Android locks channel metadata
/// after first create until the id changes.
class NotificationChannels {
  NotificationChannels._();

  static const forecastChannelId = 'RainForecastSilent';
  static const forecastChannelNameEn = 'Rain Forecast';
  static const forecastChannelDescriptionEn =
      'Weather forecast alerts without sound';

  /// Legacy; deleted on migration.
  static const legacyForecastChannelId = 'Rain';

  /// Legacy; deleted on migration.
  static const legacyPreSplitSoundChannelId = 'RainSound';

  /// Legacy; deleted on migration.
  static const legacyForecastSoundChannelId = 'RainForecastSound';

  /// Legacy; deleted on migration.
  static const legacyForecastSoundChannelIdV2 = 'RainForecastSoundV2';

  /// Primary sound channel (explicit default notification URI).
  static const forecastSoundChannelIdPrimary = 'RainForecastSoundV3';

  /// OEM fallback when primary reports no sound.
  static const forecastSoundChannelIdFallback = 'RainForecastSoundV3b';

  static String _activeForecastSoundChannelId = forecastSoundChannelIdPrimary;

  /// Active sound channel id used when scheduling.
  static String get forecastSoundChannelId => _activeForecastSoundChannelId;

  static void setActiveForecastSoundChannelId(String channelId) {
    _activeForecastSoundChannelId = channelId;
  }

  static void resetActiveForecastSoundChannelId() {
    _activeForecastSoundChannelId = forecastSoundChannelIdPrimary;
  }

  /// Current + legacy sound channel ids for shade cleanup.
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
