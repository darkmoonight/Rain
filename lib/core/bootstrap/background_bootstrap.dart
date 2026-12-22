import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rain/core/bootstrap/timezone_bootstrap.dart';
import 'package:rain/core/services/notification_channels.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:timezone/timezone.dart' as tz;

/// Shared across main and background isolates.
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

AndroidFlutterLocalNotificationsPlugin? get androidNotificationsPlugin {
  try {
    return flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
  } catch (_) {
    return null;
  }
}

const _legacyForecastChannelIds = [
  NotificationChannels.legacyForecastChannelId,
  NotificationChannels.legacyPreSplitSoundChannelId,
  NotificationChannels.legacyForecastSoundChannelId,
  NotificationChannels.legacyForecastSoundChannelIdV2,
];

const _defaultNotificationSound = UriAndroidNotificationSound(
  NotificationChannels.defaultNotificationSoundUri,
);

/// Must run before recreating forecast channels on every plugin init.
Future<void> deleteLegacyForecastNotificationChannels() async {
  final android = androidNotificationsPlugin;
  if (android == null) return;

  for (final channelId in _legacyForecastChannelIds) {
    try {
      await android.deleteNotificationChannel(channelId: channelId);
    } catch (_) {
      // Best-effort.
    }
  }
}

/// Safe to call from any isolate.
Future<void> initializeNotificationsPlugin() async {
  try {
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(),
      linux: LinuxInitializationSettings(defaultActionName: 'Rain'),
    );
    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
    await _ensureAndroidNotificationChannels();
  } catch (e, st) {
    logBackgroundError('initializeNotificationsPlugin', e, st);
  }
}

Future<void> _ensureAndroidNotificationChannels() async {
  final android = androidNotificationsPlugin;
  if (android == null) return;

  await deleteLegacyForecastNotificationChannels();

  await android.createNotificationChannel(
    AndroidNotificationChannel(
      NotificationChannels.forecastChannelId,
      NotificationChannels.forecastChannelName,
      description: NotificationChannels.forecastChannelDescription,
      importance: Importance.high,
      playSound: false,
      enableVibration: false,
    ),
  );

  final soundChannelId = await _createVerifiedForecastSoundChannel(android);
  NotificationChannels.setActiveForecastSoundChannelId(soundChannelId);

  await android.createNotificationChannel(
    AndroidNotificationChannel(
      NotificationChannels.persistentChannelId,
      NotificationChannels.persistentChannelName,
      description: NotificationChannels.persistentChannelDescription,
      importance: Importance.low,
    ),
  );
}

AndroidNotificationChannel _forecastSoundChannel(String id) =>
    AndroidNotificationChannel(
      id,
      NotificationChannels.forecastSoundChannelName,
      description: NotificationChannels.forecastSoundChannelDescription,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      sound: _defaultNotificationSound,
      audioAttributesUsage: AudioAttributesUsage.notification,
    );

/// Falls back to the V3b sound channel if the OEM reports no sound.
Future<String> _createVerifiedForecastSoundChannel(
  AndroidFlutterLocalNotificationsPlugin android,
) async {
  const primary = NotificationChannels.forecastSoundChannelIdPrimary;
  const fallback = NotificationChannels.forecastSoundChannelIdFallback;

  await android.createNotificationChannel(_forecastSoundChannel(primary));
  if (await _channelReportsSound(android, primary)) return primary;

  logBackgroundError(
    '_createVerifiedForecastSoundChannel',
    'Primary sound channel $primary reports no sound; trying $fallback',
  );
  try {
    await android.deleteNotificationChannel(channelId: primary);
  } catch (_) {
    // Best-effort.
  }
  await android.createNotificationChannel(_forecastSoundChannel(fallback));
  return fallback;
}

Future<bool> _channelReportsSound(
  AndroidFlutterLocalNotificationsPlugin android,
  String channelId,
) async {
  try {
    final channels = await android.getNotificationChannels();
    if (channels == null) return true; // Unable to verify; assume success.
    for (final channel in channels) {
      if (channel.id != channelId) continue;
      return channel.playSound;
    }
    // Missing channel is treated as a sound-verification failure.
    return false;
  } catch (e, st) {
    logBackgroundError('_channelReportsSound', e, st);
    return true;
  }
}

Future<bool> requestAndroidNotificationPermission() async {
  if (!Platform.isAndroid) return true;

  final result = await androidNotificationsPlugin
      ?.requestNotificationsPermission();
  return result != false;
}

Future<bool> requestForecastNotificationPermissions() async {
  if (Platform.isIOS) {
    final result = await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions();
    return result != false;
  }

  final android = androidNotificationsPlugin;
  await android?.requestExactAlarmsPermission();
  final result = await android?.requestNotificationsPermission();
  return result != false;
}

Future<void> prepareBackgroundIsolate() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await _initializeAppTimeZoneWithFallback();
  await initializeNotificationsPlugin();
}

Future<void> _initializeAppTimeZoneWithFallback() async {
  try {
    await initializeAppTimeZone();
  } catch (e, st) {
    logBackgroundError('initializeAppTimeZone', e, st);
    tz.setLocalLocation(tz.UTC);
  }
}

void logBackgroundError(
  String context,
  Object error, [
  StackTrace? stackTrace,
]) {
  debugLogError('RainBackground[$context]', error, stackTrace);
}
