import 'dart:io';

import '../../helpers/fixtures.dart';
import '../../helpers/test_helpers.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/services/asset_cache_service.dart';
import 'package:rain/core/services/forecast_notification_time.dart';
import 'package:rain/core/services/notification_reschedule_guard.dart';
import 'package:rain/core/services/notification_channels.dart';
import 'package:rain/core/services/notification_service.dart';
import 'package:rain/core/services/notification_sound_schedule.dart';
import 'package:rain/core/settings/app_settings_state.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/entities.dart';

/// Tracks [cancelScheduled] while exercising real reschedule/ensure logic.
class _CancelTrackingNotificationService extends NotificationService {
  _CancelTrackingNotificationService() : super(AssetCacheService());

  int cancelScheduledCalls = 0;
  int cancelExpiredCalls = 0;

  @override
  Future<void> cancelScheduled() async {
    cancelScheduledCalls++;
  }

  @override
  Future<void> cancelExpiredPendingForecastNotifications({
    required WeatherForecast cache,
    required AppSettings settings,
    int? referenceNowMillis,
  }) async {
    cancelExpiredCalls++;
    // No notifications plugin in unit tests.
  }
}

AppSettings _notificationsEnabled({int? weekdaysMask}) =>
    DomainMapper.settingsToDomain(
      Settings()
        ..notifications = true
        ..notificationWeekdaysMask = weekdaysMask,
    );

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initTestEnvironment();
  });

  group('NotificationService', () {
    late _CancelTrackingNotificationService service;
    late Directory tempDir;
    late File guardFile;

    setUp(() async {
      service = _CancelTrackingNotificationService();
      tempDir = await Directory.systemTemp.createTemp('rain_notif_test');
      guardFile = File('${tempDir.path}/forecast_reschedule_guard.txt');
      // Isolate replenish cooldown so ensure tests are not skipped after reschedule.
      setForecastRescheduleGuardTestDependencies(
        guardFileFactory: () async => guardFile,
      );
      setNotificationSoundScheduleTestDependencies(
        fileFactory: () async =>
            File('${tempDir.path}/forecast_sound_schedule.txt'),
      );
    });

    tearDown(() async {
      resetForecastRescheduleGuardTestDependencies();
      resetNotificationSoundScheduleTestDependencies();
      NotificationChannels.resetActiveForecastSoundChannelId();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'rescheduleForWeather skips when notifications are disabled',
      () async {
        await service.rescheduleForWeather(
          cache: sampleWeatherForecast(),
          settings: DomainMapper.settingsToDomain(
            Settings()..notifications = false,
          ),
          appSettings: const AppSettingsState(),
          cityLabel: 'Moscow',
        );

        expect(service.cancelScheduledCalls, 0);
      },
    );

    test('uses stable schedule-epoch notification ids', () {
      const epoch = 1_715_000_000_000;
      final slot = WeatherNotificationSlot(
        title: 'Moscow: 20°',
        body: 'Clear · 13:00',
        time: DateTime(2026, 6, 5, 13),
        icon: 'assets/icons/weather/0.png',
        scheduleEpochMillis: epoch,
      );

      final id = NotificationService.notificationIdFor(slot);

      expect(id, greaterThan(NotificationChannels.persistentNotificationId));
      expect(NotificationService.notificationIdFor(slot), id);

      final updated = WeatherNotificationSlot(
        title: 'Moscow: 21°',
        body: 'Cloudy · 13:00',
        time: slot.time,
        icon: slot.icon,
        scheduleEpochMillis: epoch,
      );
      expect(NotificationService.notificationIdFor(updated), id);
    });

    test('uses distinct ids for the same hour on different days', () {
      const timezone = 'Europe/Moscow';
      const offset = 10800;
      final day1Epoch = forecastScheduleEpochMillis(
        DateTime(2026, 6, 5, 13),
        timezone,
        utcOffsetSeconds: offset,
      );
      final day2Epoch = forecastScheduleEpochMillis(
        DateTime(2026, 6, 6, 13),
        timezone,
        utcOffsetSeconds: offset,
      );

      final id1 = NotificationService.notificationIdFor(
        WeatherNotificationSlot(
          title: 'a',
          body: 'b',
          time: DateTime(2026, 6, 5, 13),
          icon: 'icon',
          scheduleEpochMillis: day1Epoch,
        ),
      );
      final id2 = NotificationService.notificationIdFor(
        WeatherNotificationSlot(
          title: 'a',
          body: 'b',
          time: DateTime(2026, 6, 6, 13),
          icon: 'icon',
          scheduleEpochMillis: day2Epoch,
        ),
      );

      expect(id1, isNot(id2));
    });

    test(
      'forecastNotificationIdsToCancel keeps plan ids and skips persistent',
      () {
        const persistent = NotificationChannels.persistentNotificationId;
        final toCancel = NotificationService.forecastNotificationIdsToCancel(
          candidateIds: [persistent, 10, 20, 30],
          keepIds: {20},
        );

        expect(toCancel, {10, 30});
        expect(toCancel.contains(persistent), isFalse);
        expect(toCancel.contains(20), isFalse);
      },
    );

    test('olderActiveForecastIdsToCancel keeps only the newest id', () {
      const persistent = NotificationChannels.persistentNotificationId;

      expect(NotificationService.olderActiveForecastIdsToCancel([10, 20, 30]), {
        10,
        20,
      });
      expect(NotificationService.olderActiveForecastIdsToCancel([42]), isEmpty);
      expect(
        NotificationService.olderActiveForecastIdsToCancel([
          persistent,
          10,
          30,
        ]),
        {10},
      );
      expect(
        NotificationService.olderActiveForecastIdsToCancel([persistent]),
        isEmpty,
      );
    });

    test(
      'isForecastActiveNotification filters by channel and skips persistent',
      () {
        const persistent = NotificationChannels.persistentNotificationId;

        expect(
          NotificationService.isForecastActiveNotification(
            const ActiveNotification(
              id: 10,
              channelId: NotificationChannels.forecastChannelId,
            ),
          ),
          isTrue,
        );
        expect(
          NotificationService.isForecastActiveNotification(
            ActiveNotification(
              id: 11,
              channelId: NotificationChannels.forecastSoundChannelId,
            ),
          ),
          isTrue,
        );
        expect(
          NotificationService.isForecastActiveNotification(
            const ActiveNotification(
              id: 14,
              channelId: NotificationChannels.legacyForecastSoundChannelId,
            ),
          ),
          isTrue,
        );
        expect(
          NotificationService.isForecastActiveNotification(
            const ActiveNotification(
              id: 15,
              channelId: NotificationChannels.legacyForecastSoundChannelIdV2,
            ),
          ),
          isTrue,
        );
        expect(
          NotificationService.isForecastActiveNotification(
            const ActiveNotification(
              id: 16,
              channelId: NotificationChannels.forecastSoundChannelIdFallback,
            ),
          ),
          isTrue,
        );
        expect(
          NotificationService.isForecastActiveNotification(
            const ActiveNotification(
              id: 17,
              channelId: NotificationChannels.legacyForecastChannelId,
            ),
          ),
          isTrue,
        );
        expect(
          NotificationService.isForecastActiveNotification(
            const ActiveNotification(
              id: 18,
              channelId: NotificationChannels.legacyPreSplitSoundChannelId,
            ),
          ),
          isTrue,
        );
        expect(
          NotificationService.isForecastActiveNotification(
            const ActiveNotification(
              id: persistent,
              channelId: NotificationChannels.persistentChannelId,
            ),
          ),
          isFalse,
        );
        expect(
          NotificationService.isForecastActiveNotification(
            const ActiveNotification(
              id: 12,
              channelId: NotificationChannels.persistentChannelId,
            ),
          ),
          isFalse,
        );
        expect(
          NotificationService.isForecastActiveNotification(
            const ActiveNotification(id: 13),
          ),
          isTrue,
        );
      },
    );

    test(
      'sound channel is V3 and sound details use URI + notification usage',
      () {
        expect(
          NotificationChannels.forecastSoundChannelId,
          NotificationChannels.forecastSoundChannelIdPrimary,
        );
        expect(
          NotificationChannels.legacyForecastSoundChannelId,
          'RainForecastSound',
        );
        expect(
          NotificationChannels.legacyForecastSoundChannelIdV2,
          'RainForecastSoundV2',
        );

        final details = NotificationService.forecastAndroidDetails(
          '/tmp/icon.png',
          playSound: true,
        );
        expect(details.channelId, NotificationChannels.forecastSoundChannelId);
        expect(details.playSound, isTrue);
        expect(details.audioAttributesUsage, AudioAttributesUsage.notification);
        expect(
          details.sound,
          isA<UriAndroidNotificationSound>().having(
            (s) => s.sound,
            'sound',
            NotificationChannels.defaultNotificationSoundUri,
          ),
        );

        final silent = NotificationService.forecastAndroidDetails(
          '/tmp/icon.png',
          playSound: false,
        );
        expect(silent.channelId, NotificationChannels.forecastChannelId);
        expect(silent.playSound, isFalse);
      },
    );

    test('forecast details keep timeoutAfter for silent and sound alerts', () {
      const timeoutAfter = 60 * 60 * 1000;
      final silent = NotificationService.forecastAndroidDetails(
        '/tmp/icon.png',
        playSound: false,
        timeoutAfter: timeoutAfter,
      );
      final sound = NotificationService.forecastAndroidDetails(
        '/tmp/icon.png',
        playSound: true,
        timeoutAfter: timeoutAfter,
      );
      expect(silent.timeoutAfter, timeoutAfter);
      expect(sound.timeoutAfter, timeoutAfter);
    });

    test('forecastTimeoutAfterMillis lasts until the next slot', () {
      WeatherNotificationSlot slot(int epoch) => WeatherNotificationSlot(
        title: 't',
        body: 'b',
        time: DateTime.fromMillisecondsSinceEpoch(epoch, isUtc: true),
        icon: 'icon',
        scheduleEpochMillis: epoch,
      );
      final slots = [
        slot(1_000),
        slot(1_000 + 3_600_000),
        slot(1_000 + 10_800_000),
      ];

      expect(
        NotificationService.forecastTimeoutAfterMillis(
          slots: slots,
          index: 0,
          intervalHours: 1,
        ),
        3_600_000,
      );
      expect(
        NotificationService.forecastTimeoutAfterMillis(
          slots: slots,
          index: 1,
          intervalHours: 1,
        ),
        7_200_000,
      );
      expect(
        NotificationService.forecastTimeoutAfterMillis(
          slots: slots,
          index: 2,
          intervalHours: 2,
        ),
        7_200_000,
      );
    });

    test('persisted sound schedule round-trips with channel id', () async {
      expect(await readScheduledNotificationSoundState(), isNull);

      await writeScheduledNotificationSound(
        true,
        channelId: 'RainForecastSoundV3',
      );
      final withSound = await readScheduledNotificationSoundState();
      expect(withSound?.withSound, isTrue);
      expect(withSound?.channelId, 'RainForecastSoundV3');
      expect(await readScheduledNotificationSound(), isTrue);

      await writeScheduledNotificationSound(false);
      final silent = await readScheduledNotificationSoundState();
      expect(silent?.withSound, isFalse);
      expect(silent?.channelId, isNull);

      // Legacy one-char rows still parse.
      expect(parseScheduledNotificationSound('1')?.withSound, isTrue);
      expect(parseScheduledNotificationSound('1')?.channelId, isNull);
      expect(
        parseScheduledNotificationSound('1|RainForecastSoundV3b')?.channelId,
        'RainForecastSoundV3b',
      );

      await clearScheduledNotificationSound();
      expect(await readScheduledNotificationSoundState(), isNull);
    });

    test('scheduledSoundStateMismatchesSettings detects sound and channel', () {
      const settingsSoundOn = AppSettings(notificationSound: true);
      const settingsSoundOff = AppSettings(notificationSound: false);

      expect(
        NotificationService.scheduledSoundStateMismatchesSettings(
          const ScheduledNotificationSoundState(withSound: false),
          settingsSoundOn,
        ),
        isTrue,
      );
      expect(
        NotificationService.scheduledSoundStateMismatchesSettings(
          const ScheduledNotificationSoundState(withSound: true),
          settingsSoundOff,
        ),
        isTrue,
      );
      expect(
        NotificationService.scheduledSoundStateMismatchesSettings(
          const ScheduledNotificationSoundState(
            withSound: true,
            channelId: 'RainForecastSoundV3',
          ),
          settingsSoundOn,
          activeSoundChannelId: 'RainForecastSoundV3b',
        ),
        isTrue,
      );
      expect(
        NotificationService.scheduledSoundStateMismatchesSettings(
          const ScheduledNotificationSoundState(
            withSound: true,
            channelId: 'RainForecastSoundV3',
          ),
          settingsSoundOn,
          activeSoundChannelId: 'RainForecastSoundV3',
        ),
        isFalse,
      );
      // Legacy rows without channel id do not force channel mismatch.
      expect(
        NotificationService.scheduledSoundStateMismatchesSettings(
          const ScheduledNotificationSoundState(withSound: true),
          settingsSoundOn,
          activeSoundChannelId: 'RainForecastSoundV3b',
        ),
        isFalse,
      );
    });

    test('activeForecastIdsToCancel clearAll vs keep-newest', () {
      expect(
        NotificationService.activeForecastIdsToCancel(
          activeForecastIds: [10, 20, 30],
          clearAll: true,
        ),
        {10, 20, 30},
      );
      expect(
        NotificationService.activeForecastIdsToCancel(
          activeForecastIds: [10, 20, 30],
          clearAll: false,
        ),
        {10, 20},
      );
    });

    test(
      'rescheduleForWeather does not cancel when cache lacks notification data',
      () async {
        await service.rescheduleForWeather(
          cache: const WeatherForecast(),
          settings: _notificationsEnabled(),
          appSettings: const AppSettingsState(),
          cityLabel: 'Moscow',
        );

        expect(service.cancelScheduledCalls, 0);
      },
    );

    test(
      'rescheduleForWeather cancels when valid cache has no matching slots',
      () async {
        await service.rescheduleForWeather(
          cache: sampleFutureWeatherForecast(),
          settings: _notificationsEnabled(weekdaysMask: 0),
          appSettings: const AppSettingsState(
            timeStart: '00:00',
            timeEnd: '23:59',
          ),
          cityLabel: 'Moscow',
        );

        expect(service.cancelScheduledCalls, 1);
      },
    );

    test(
      'rescheduleForWeather cancels before scheduling when slots exist',
      () async {
        await service.rescheduleForWeather(
          cache: sampleFutureWeatherForecast(),
          settings: _notificationsEnabled(),
          appSettings: const AppSettingsState(
            timeStart: '00:00',
            timeEnd: '23:59',
          ),
          cityLabel: 'Moscow',
        );

        expect(service.cancelScheduledCalls, 1);
      },
    );

    test(
      'ensureForecastNotificationsScheduled cancels when plan is empty',
      () async {
        await service.ensureForecastNotificationsScheduled(
          cache: sampleFutureWeatherForecast(),
          settings: _notificationsEnabled(weekdaysMask: 0),
          appSettings: const AppSettingsState(
            timeStart: '00:00',
            timeEnd: '23:59',
          ),
          cityLabel: 'Moscow',
        );

        expect(service.cancelExpiredCalls, 1);
        expect(service.cancelScheduledCalls, 1);
      },
    );

    test(
      'ensureForecastNotificationsScheduled skips cancel when cache invalid',
      () async {
        await service.ensureForecastNotificationsScheduled(
          cache: const WeatherForecast(),
          settings: _notificationsEnabled(),
          appSettings: const AppSettingsState(),
          cityLabel: 'Moscow',
        );

        expect(service.cancelScheduledCalls, 0);
      },
    );

    test('buildPersistentNotificationContent uses current hour', () {
      final cache = sampleWeatherForecast();
      final content = buildPersistentNotificationContent(
        cache: cache,
        settings: DomainMapper.settingsToDomain(
          Settings()..degrees = 'celsius',
        ),
        cityLabel: 'Moscow',
      );

      expect(content, isNotNull);
      expect(content!.title, contains('Moscow'));
      expect(content.body, isNotEmpty);
    });

    test('updatePersistentNotification is a no-op when disabled', () async {
      await service.updatePersistentNotification(
        cache: sampleWeatherForecast(),
        settings: DomainMapper.settingsToDomain(
          Settings()..persistentNotification = false,
        ),
        cityLabel: 'Moscow',
      );
    });
  });
}
