import 'package:rain/i18n/tr.dart';

/// Channel ids are stable because Android locks metadata until the id changes.
///
/// Localized names fall back to English.
class NotificationChannels {
  NotificationChannels._();

  static const forecastChannelId = 'RainForecastSilent';
  static const forecastChannelNameEn = 'Rain Forecast';
  static const forecastChannelDescriptionEn =
      'Weather forecast alerts without sound';

  static const legacyForecastChannelId = 'Rain';

  static const legacyPreSplitSoundChannelId = 'RainSound';

  static const legacyForecastSoundChannelId = 'RainForecastSound';

  static const legacyForecastSoundChannelIdV2 = 'RainForecastSoundV2';

  /// Uses the explicit default notification URI.
  static const forecastSoundChannelIdPrimary = 'RainForecastSoundV3';

  /// OEM fallback when primary reports no sound.
  static const forecastSoundChannelIdFallback = 'RainForecastSoundV3b';

  static String _activeForecastSoundChannelId = forecastSoundChannelIdPrimary;

  static String get forecastSoundChannelId => _activeForecastSoundChannelId;

  static void setActiveForecastSoundChannelId(String channelId) {
    _activeForecastSoundChannelId = channelId;
  }

  static void resetActiveForecastSoundChannelId() {
    _activeForecastSoundChannelId = forecastSoundChannelIdPrimary;
  }

  /// Includes legacy ids so shade cleanup can still match old channels.
  static const forecastSoundChannelIds = {
    legacyPreSplitSoundChannelId,
    legacyForecastSoundChannelId,
    legacyForecastSoundChannelIdV2,
    forecastSoundChannelIdPrimary,
    forecastSoundChannelIdFallback,
  };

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
