import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rain/core/bootstrap/background_bootstrap.dart';
import 'package:rain/core/services/forecast_notification_time.dart';
import 'package:rain/core/services/notification_channels.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationScheduler {
  static AndroidNotificationDetails forecastAndroidDetails(
    String imagePath, {
    required bool playSound,
    int? timeoutAfter,
  }) {
    if (playSound) {
      return AndroidNotificationDetails(
        NotificationChannels.forecastSoundChannelId,
        NotificationChannels.forecastSoundChannelName,
        channelDescription:
            NotificationChannels.forecastSoundChannelDescription,
        icon: 'ic_notification',
        priority: Priority.high,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        sound: const UriAndroidNotificationSound(
          NotificationChannels.defaultNotificationSoundUri,
        ),
        audioAttributesUsage: AudioAttributesUsage.notification,
        largeIcon: FilePathAndroidBitmap(imagePath),
        timeoutAfter: timeoutAfter,
      );
    }

    return AndroidNotificationDetails(
      NotificationChannels.forecastChannelId,
      NotificationChannels.forecastChannelName,
      channelDescription: NotificationChannels.forecastChannelDescription,
      icon: 'ic_notification',
      priority: Priority.high,
      importance: Importance.high,
      playSound: false,
      enableVibration: false,
      silent: true,
      largeIcon: FilePathAndroidBitmap(imagePath),
      timeoutAfter: timeoutAfter,
    );
  }

  static Future<void> showScheduled({
    required int id,
    required String title,
    required String body,
    required String imagePath,
    required int scheduleEpochMillis,
    required AndroidScheduleMode scheduleMode,
    required tz.Location tzLocation,
    required int deviceNowMillis,
    required bool playSound,
    required int timeoutAfter,
  }) async {
    final aligned = alignScheduleEpochForPlugin(
      scheduleEpochMillis: scheduleEpochMillis,
      deviceNowMillis: deviceNowMillis,
    );
    if (aligned == null) return;

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.fromMillisecondsSinceEpoch(
          tzLocation,
          aligned,
        ),
        notificationDetails: NotificationDetails(
          android: forecastAndroidDetails(
            imagePath,
            playSound: playSound,
            timeoutAfter: timeoutAfter,
          ),
          iOS: DarwinNotificationDetails(
            presentSound: playSound,
            sound: playSound ? 'default' : null,
          ),
        ),
        androidScheduleMode: scheduleMode,
        payload: imagePath,
      );
    } catch (e, stackTrace) {
      debugLogError('NotificationScheduler.showScheduled', e, stackTrace);
    }
  }

  static Future<AndroidScheduleMode> androidScheduleMode(
    AndroidFlutterLocalNotificationsPlugin? android,
  ) async {
    try {
      final canScheduleExact =
          await android?.canScheduleExactNotifications() ?? false;
      if (canScheduleExact) {
        return AndroidScheduleMode.alarmClock;
      }
      return AndroidScheduleMode.inexactAllowWhileIdle;
    } catch (e, st) {
      debugLogError('NotificationScheduler.scheduleMode', e, st);
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
  }
}
