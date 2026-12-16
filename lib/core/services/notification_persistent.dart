import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rain/core/bootstrap/background_bootstrap.dart';
import 'package:rain/core/services/asset_cache_service.dart';
import 'package:rain/core/services/notification_channels.dart';
import 'package:rain/core/services/notification_content_builder.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/weather/weather_icon_theme.dart';
import 'package:rain/domain/entities/entities.dart';

/// Shows and cancels the ongoing "current weather" status-bar notification.
class NotificationPersistent {
  NotificationPersistent(this._assets, {required this.onShown});

  final AssetCacheService _assets;

  /// Called after a successful show so callers can clear hourly shade twins.
  final Future<void> Function() onShown;

  /// Android [Notification.FLAG_NO_CLEAR] — not removed by "Clear all".
  static final Int32List _flags = Int32List.fromList([32]);

  Future<void> update({
    required WeatherForecast cache,
    required AppSettings settings,
    required String cityLabel,
  }) async {
    if (!settings.persistentNotification) return;

    final content = buildPersistentNotificationContent(
      cache: cache,
      settings: settings,
      cityLabel: cityLabel,
    );
    if (content == null) return;

    try {
      final imagePath = await _assets.getLocalImagePath(
        content.icon,
        assetRoot: WeatherIconTheme.assetRoot(settings.weatherIconTheme),
      );
      await flutterLocalNotificationsPlugin.show(
        id: NotificationChannels.persistentNotificationId,
        title: content.title,
        body: content.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            NotificationChannels.persistentChannelId,
            NotificationChannels.persistentChannelName,
            channelDescription:
                NotificationChannels.persistentChannelDescription,
            icon: 'ic_notification',
            priority: Priority.low,
            importance: Importance.low,
            category: AndroidNotificationCategory.service,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            playSound: false,
            enableVibration: false,
            additionalFlags: _flags,
            largeIcon: FilePathAndroidBitmap(imagePath),
          ),
        ),
        payload: imagePath,
      );
      await onShown();
    } catch (e, stackTrace) {
      debugLogError('NotificationPersistent.update', e, stackTrace);
    }
  }

  Future<void> cancel() => flutterLocalNotificationsPlugin.cancel(
    id: NotificationChannels.persistentNotificationId,
  );
}
