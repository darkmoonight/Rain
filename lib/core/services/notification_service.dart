import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rain/core/bootstrap/background_bootstrap.dart';
import 'package:rain/core/services/asset_cache_service.dart';
import 'package:rain/core/services/forecast_notification_time.dart';
import 'package:rain/core/services/notification_content_builder.dart';
import 'package:rain/core/services/notification_reschedule_guard.dart';
import 'package:rain/core/services/notification_channels.dart';
import 'package:rain/core/services/notification_forecast_ids.dart'
    as forecast_ids;
import 'package:rain/core/services/notification_persistent.dart';
import 'package:rain/core/services/notification_scheduler.dart';
import 'package:rain/core/services/notification_sound_schedule.dart';
import 'package:rain/core/settings/app_settings_state.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/weather/weather_cache_validator.dart';
import 'package:rain/core/weather/weather_icon_theme.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:rain/domain/entities/entities.dart';

export 'package:rain/core/services/notification_content_builder.dart';

class NotificationService {
  NotificationService(this._assets, {this.notificationsEnabled});

  final AssetCacheService _assets;

  /// Live notifications flag; falls back to the snapshot passed into scheduling.
  final bool Function()? notificationsEnabled;
  Future<void>? _rescheduleInFlight;

  /// Isolate-local; persisted sound/channel lives on disk.
  bool? _scheduledWithSound;

  String? _scheduledSoundChannelId;

  @visibleForTesting
  int lastScheduledSlotCount = 0;

  @visibleForTesting
  bool? get scheduledWithSound => _scheduledWithSound;

  @visibleForTesting
  String? get scheduledSoundChannelId => _scheduledSoundChannelId;

  Future<void> _awaitRescheduleIdle() async {
    while (_rescheduleInFlight != null) {
      await _rescheduleInFlight;
    }
  }

  static Set<int> _pendingForecastNotificationIds(
    List<PendingNotificationRequest> pending,
  ) => forecast_ids.pendingForecastNotificationIds(pending);

  @visibleForTesting
  static Set<int> forecastNotificationIdsToCancel({
    required Iterable<int> candidateIds,
    required Set<int> keepIds,
  }) => forecast_ids.forecastNotificationIdsToCancel(
    candidateIds: candidateIds,
    keepIds: keepIds,
  );

  @visibleForTesting
  static Set<int> olderActiveForecastIdsToCancel(Iterable<int> activeIds) =>
      forecast_ids.olderActiveForecastIdsToCancel(activeIds);

  /// Excludes the persistent notification; a missing channel id still counts.
  @visibleForTesting
  static bool isForecastActiveNotification(ActiveNotification notification) =>
      forecast_ids.isForecastActiveNotification(notification);

  @visibleForTesting
  static bool isForecastSoundChannelId(String channelId) =>
      forecast_ids.isForecastSoundChannelId(channelId);

  @visibleForTesting
  static List<int> activeForecastIdsFrom(Iterable<ActiveNotification> active) =>
      forecast_ids.activeForecastIdsFrom(active);

  @visibleForTesting
  static Set<int> activeForecastIdsToCancel({
    required Iterable<int> activeForecastIds,
    required bool clearAll,
  }) => forecast_ids.activeForecastIdsToCancel(
    activeForecastIds: activeForecastIds,
    clearAll: clearAll,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      androidNotificationsPlugin;

  /// Does not wait for an in-flight reschedule and never cancels the persistent notification.
  Future<void> _cancelForecastNotificationsExcept(Set<int> keepIds) async {
    if (keepIds.isEmpty) {
      await cancelScheduled();
    } else {
      await _cancelPendingOutsidePlan(keepIds);
    }
    await _cancelActiveForecast(clearAll: keepIds.isEmpty, keepIds: keepIds);
  }

  Future<void> _cancelPendingOutsidePlan(Set<int> planIds) async {
    if (planIds.isEmpty) {
      await cancelScheduled();
      return;
    }
    final pending = await flutterLocalNotificationsPlugin
        .pendingNotificationRequests();
    final pendingToCancel = forecastNotificationIdsToCancel(
      candidateIds: _pendingForecastNotificationIds(pending),
      keepIds: planIds,
    );
    for (final id in pendingToCancel) {
      await flutterLocalNotificationsPlugin.cancel(id: id);
    }
  }

  Future<List<ActiveNotification>> _activeNotifications() async =>
      await _android?.getActiveNotifications() ?? [];

  Future<void> _cancelActiveNotifications(
    Iterable<ActiveNotification> notifications,
  ) async {
    for (final notification in notifications) {
      final id = notification.id;
      if (id == null || id == NotificationChannels.persistentNotificationId) {
        continue;
      }
      await flutterLocalNotificationsPlugin.cancel(
        id: id,
        tag: notification.tag,
      );
    }
  }

  Future<void> _cancelActiveForecast({
    required bool clearAll,
    Set<int> keepIds = const {},
  }) async {
    final active = await _activeNotifications();
    final forecastActive = [
      for (final notification in active)
        if (isForecastActiveNotification(notification)) notification,
    ];
    if (forecastActive.isEmpty) return;

    if (clearAll) {
      await _cancelActiveNotifications(forecastActive);
      return;
    }

    if (keepIds.isNotEmpty) {
      await _cancelActiveNotifications([
        for (final notification in forecastActive)
          if (!keepIds.contains(notification.id)) notification,
      ]);
      return;
    }

    final toCancel = olderActiveForecastIdsToCancel(
      activeForecastIdsFrom(forecastActive),
    );
    if (toCancel.isEmpty) return;
    await _cancelActiveNotifications([
      for (final notification in forecastActive)
        if (toCancel.contains(notification.id)) notification,
    ]);
  }

  /// Shade prune clears all hourly alerts when persistent is on, otherwise keeps the newest.
  ///
  /// Skips during the cross-isolate cooldown after [rescheduleForWeather].
  Future<void> ensureForecastNotificationsScheduled({
    required WeatherForecast cache,
    required AppSettings settings,
    required AppSettingsState appSettings,
    required String cityLabel,
  }) async {
    if (!settings.notifications) return;

    await _awaitRescheduleIdle();
    if (await shouldSkipForecastReplenish()) return;

    final plan = buildForecastNotificationPlan(
      cache: cache,
      settings: settings,
      appSettings: appSettings,
      cityLabel: cityLabel,
    );
    final hasValidCache = WeatherCacheValidator.hasNotificationSlotData(cache);
    if (plan.slots.isEmpty && !hasValidCache) return;

    await cancelExpiredPendingForecastNotifications(
      cache: cache,
      settings: settings,
    );

    final scheduled = await _resolvedScheduledSoundState();
    if (plan.slots.isNotEmpty &&
        scheduled != null &&
        _scheduledSoundStateMismatchesSettings(scheduled, settings)) {
      final existingPending = await flutterLocalNotificationsPlugin
          .pendingNotificationRequests();
      if (_pendingForecastNotificationIds(existingPending).isNotEmpty) {
        await rescheduleForWeather(
          cache: cache,
          settings: settings,
          appSettings: appSettings,
          cityLabel: cityLabel,
        );
        return;
      }
    }

    final planIds = {for (final slot in plan.slots) notificationIdFor(slot)};
    await _cancelPendingOutsidePlan(planIds);

    final clearAllActive =
        settings.persistentNotification || plan.slots.isEmpty;
    await _cancelActiveForecast(clearAll: clearAllActive);
    if (plan.slots.isEmpty) return;

    final pending = await flutterLocalNotificationsPlugin
        .pendingNotificationRequests();
    final pendingIds = _pendingForecastNotificationIds(pending);

    final missingSlots = plan.slots
        .where((slot) => !pendingIds.contains(notificationIdFor(slot)))
        .toList();
    if (missingSlots.isEmpty) return;

    await _scheduleSlots(
      plan: plan,
      cache: cache,
      settings: settings,
      appSettings: appSettings,
      onlyIds: {for (final slot in missingSlots) notificationIdFor(slot)},
    );
  }

  /// Lifetime of a forecast alert: until the next planned slot, or [intervalHours].
  @visibleForTesting
  static int forecastTimeoutAfterMillis({
    required List<WeatherNotificationSlot> slots,
    required int index,
    required int intervalHours,
  }) {
    if (index >= 0 && index + 1 < slots.length) {
      final delta =
          slots[index + 1].scheduleEpochMillis -
          slots[index].scheduleEpochMillis;
      if (delta > 0) return delta;
    }
    final hours = intervalHours < 1 ? 1 : intervalHours;
    return hours * Duration.millisecondsPerHour;
  }

  Future<void> _scheduleSlots({
    required ForecastNotificationPlan plan,
    required WeatherForecast cache,
    required AppSettings settings,
    required AppSettingsState appSettings,
    Set<int>? onlyIds,
  }) async {
    final slots = plan.slots;
    if (slots.isEmpty) {
      lastScheduledSlotCount = 0;
      return;
    }

    final iconRoot = WeatherIconTheme.assetRoot(settings.weatherIconTheme);
    final scheduleMode = await _androidScheduleMode();
    final deviceNowMillis = deviceUtcNowMillis();
    final tzLocation = notificationTzLocation(cache.timezone);
    final alarm = plan.alarm;

    final iconPaths = <String, String>{};
    try {
      for (final icon in {for (final slot in slots) slot.icon}) {
        iconPaths[icon] = await _assets.getLocalImagePath(
          icon,
          assetRoot: iconRoot,
        );
      }
    } catch (e, stackTrace) {
      debugLogError('NotificationService._scheduleSlots', e, stackTrace);
      lastScheduledSlotCount = 0;
      return;
    }

    var scheduledCount = 0;
    for (var i = 0; i < slots.length; i++) {
      final slot = slots[i];
      final id = notificationIdFor(slot);
      if (onlyIds != null && !onlyIds.contains(id)) continue;
      // Live flag may change while icons load.
      final enabled = notificationsEnabled?.call() ?? settings.notifications;
      if (!enabled) break;
      final scheduleMillis = resolveAlarmEpochMillis(
        nowMillis: alarm.nowMillis,
        deviceNowMillis: deviceNowMillis,
        slotEpochMillis: slot.scheduleEpochMillis,
      );
      if (scheduleMillis == null) continue;

      await _showScheduled(
        id,
        slot.title,
        slot.body,
        imagePath: iconPaths[slot.icon]!,
        scheduleEpochMillis: scheduleMillis,
        scheduleMode: scheduleMode,
        tzLocation: tzLocation,
        deviceNowMillis: deviceNowMillis,
        playSound: settings.notificationSound,
        timeoutAfter: forecastTimeoutAfterMillis(
          slots: slots,
          index: i,
          intervalHours: appSettings.timeRange,
        ),
      );
      scheduledCount++;
      // Yield so a long replan does not stall the main isolate.
      if (i.isOdd) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    lastScheduledSlotCount = scheduledCount;
    if (scheduledCount > 0) {
      final withSound = settings.notificationSound;
      final channelId = withSound
          ? NotificationChannels.forecastSoundChannelId
          : null;
      _scheduledWithSound = withSound;
      _scheduledSoundChannelId = channelId;
      await writeScheduledNotificationSound(withSound, channelId: channelId);
    }
  }

  Future<ScheduledNotificationSoundState?>
  _resolvedScheduledSoundState() async {
    if (_scheduledWithSound != null) {
      return ScheduledNotificationSoundState(
        withSound: _scheduledWithSound!,
        channelId: _scheduledSoundChannelId,
      );
    }
    return readScheduledNotificationSoundState();
  }

  @visibleForTesting
  static bool scheduledSoundStateMismatchesSettings(
    ScheduledNotificationSoundState scheduled,
    AppSettings settings, {
    String? activeSoundChannelId,
  }) {
    if (scheduled.withSound != settings.notificationSound) return true;
    if (!settings.notificationSound) return false;
    final channelId = scheduled.channelId;
    if (channelId == null || channelId.isEmpty) return false;
    final active =
        activeSoundChannelId ?? NotificationChannels.forecastSoundChannelId;
    return channelId != active;
  }

  bool _scheduledSoundStateMismatchesSettings(
    ScheduledNotificationSoundState scheduled,
    AppSettings settings,
  ) => scheduledSoundStateMismatchesSettings(scheduled, settings);

  /// Drops pending alarms past the grace window so delayed delivery is not hours late.
  Future<void> cancelExpiredPendingForecastNotifications({
    required WeatherForecast cache,
    required AppSettings settings,
    int? referenceNowMillis,
  }) async {
    if (!settings.notifications) return;

    final pending = await flutterLocalNotificationsPlugin
        .pendingNotificationRequests();
    if (pending.isEmpty) return;

    final pendingIds = _pendingForecastNotificationIds(pending);
    if (pendingIds.isEmpty) return;

    final expiredIds = expiredForecastNotificationIds(
      cache: cache,
      settings: settings,
      notificationIdForEpoch: notificationIdForEpoch,
      referenceNowMillis: referenceNowMillis,
    ).where(pendingIds.contains).toSet();

    for (final id in expiredIds) {
      await flutterLocalNotificationsPlugin.cancel(id: id);
    }
  }

  /// Stays above the persistent notification id.
  @visibleForTesting
  static int notificationIdForEpoch(int scheduleEpochMillis) {
    var id = scheduleEpochMillis & 0x7fffffff;
    if (id <= NotificationChannels.persistentNotificationId) {
      id += NotificationChannels.persistentNotificationId + 1;
    }
    return id;
  }

  /// Uses the UTC epoch so the same wall-clock hour on different days keeps distinct ids.
  @visibleForTesting
  static int notificationIdFor(WeatherNotificationSlot slot) {
    return notificationIdForEpoch(slot.scheduleEpochMillis);
  }

  /// Leaves pending alarms untouched when the cache has no hourly data.
  Future<void> rescheduleForWeather({
    required WeatherForecast cache,
    required AppSettings settings,
    required AppSettingsState appSettings,
    required String cityLabel,
  }) async {
    if (!settings.notifications) return;

    final plan = buildForecastNotificationPlan(
      cache: cache,
      settings: settings,
      appSettings: appSettings,
      cityLabel: cityLabel,
    );

    final hasValidCache = WeatherCacheValidator.hasNotificationSlotData(cache);
    if (plan.slots.isEmpty) {
      if (!hasValidCache) return;

      await _awaitRescheduleIdle();
      final done = Completer<void>();
      _rescheduleInFlight = done.future;
      try {
        await markForecastRescheduleCompleted();
        await _cancelForecastNotificationsExcept(const {});
        await _clearScheduledSoundFlag();
      } finally {
        await markForecastRescheduleCompleted();
        done.complete();
        _rescheduleInFlight = null;
      }
      return;
    }

    await _awaitRescheduleIdle();
    final done = Completer<void>();
    _rescheduleInFlight = done.future;
    try {
      await markForecastRescheduleCompleted();
      await _cancelForecastNotificationsExcept(const {});
      await _scheduleSlots(
        plan: plan,
        cache: cache,
        settings: settings,
        appSettings: appSettings,
      );
    } finally {
      await markForecastRescheduleCompleted();
      done.complete();
      _rescheduleInFlight = null;
    }
  }

  NotificationPersistent get _persistent => NotificationPersistent(
    _assets,
    onShown: () => _cancelActiveForecast(clearAll: true),
  );

  Future<void> updatePersistentNotification({
    required WeatherForecast cache,
    required AppSettings settings,
    required String cityLabel,
  }) => _persistent.update(
    cache: cache,
    settings: settings,
    cityLabel: cityLabel,
  );

  Future<void> cancelPersistentNotification() => _persistent.cancel();

  Future<void> cancelScheduled() async {
    final pending = await flutterLocalNotificationsPlugin
        .pendingNotificationRequests();
    for (final notification in pending) {
      if (notification.id == NotificationChannels.persistentNotificationId) {
        continue;
      }
      await flutterLocalNotificationsPlugin.cancel(id: notification.id);
    }
  }

  /// Leaves the persistent notification; waits for an in-flight reschedule.
  Future<void> cancelForecastNotifications() async {
    await _awaitRescheduleIdle();
    try {
      await _cancelForecastNotificationsExcept(const {});
      await _clearScheduledSoundFlag();
    } catch (e, stackTrace) {
      debugLogError(
        'NotificationService.cancelForecastNotifications',
        e,
        stackTrace,
      );
    }
  }

  Future<void> _clearScheduledSoundFlag() async {
    _scheduledWithSound = null;
    _scheduledSoundChannelId = null;
    await clearScheduledNotificationSound();
  }

  Future<void> cancelAll() => flutterLocalNotificationsPlugin.cancelAll();

  @visibleForTesting
  static AndroidNotificationDetails forecastAndroidDetails(
    String imagePath, {
    required bool playSound,
    int? timeoutAfter,
  }) => NotificationScheduler.forecastAndroidDetails(
    imagePath,
    playSound: playSound,
    timeoutAfter: timeoutAfter,
  );

  Future<void> _showScheduled(
    int id,
    String title,
    String body, {
    required String imagePath,
    required int scheduleEpochMillis,
    required AndroidScheduleMode scheduleMode,
    required tz.Location tzLocation,
    required int deviceNowMillis,
    required bool playSound,
    required int timeoutAfter,
  }) => NotificationScheduler.showScheduled(
    id: id,
    title: title,
    body: body,
    imagePath: imagePath,
    scheduleEpochMillis: scheduleEpochMillis,
    scheduleMode: scheduleMode,
    tzLocation: tzLocation,
    deviceNowMillis: deviceNowMillis,
    playSound: playSound,
    timeoutAfter: timeoutAfter,
  );

  Future<AndroidScheduleMode> _androidScheduleMode() =>
      NotificationScheduler.androidScheduleMode(_android);
}
