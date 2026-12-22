import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/settings/clock_skew_persistence.dart';
import 'package:rain/core/navigation/app_router.dart';
import 'package:rain/core/services/location_permission_failure.dart';
import 'package:rain/core/services/network_cache_handler.dart';
import 'package:rain/core/settings/app_settings_notifier.dart';
import 'package:rain/core/utils/async_queue.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/fire_and_forget.dart';
import 'package:rain/core/utils/location_label.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/core/weather/aqi_series.dart';
import 'package:rain/core/weather/location_timezone_helper.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/core/weather/weather_cache_validator.dart';
import 'package:rain/core/services/widget_background_service.dart';
import 'package:rain/features/weather/application/main_cities_sync.dart';
import 'package:rain/features/weather/application/weather_side_effects.dart';
import 'package:rain/features/weather/application/main_weather_state.dart';
import 'package:rain/domain/entities/entities.dart';
export 'package:rain/features/weather/application/main_weather_state.dart';
part 'main_weather_location.dart';
part 'main_weather_refresh.dart';
part 'main_weather_cache.dart';
part 'main_weather_notifications.dart';

final mainWeatherNotifierProvider =
    NotifierProvider<MainWeatherNotifier, MainWeatherState>(
      MainWeatherNotifier.new,
    );

abstract class _MainWeatherNotifierCore extends Notifier<MainWeatherState> {
  final _queue = AsyncQueue();

  WeatherSideEffects get _sideEffects => WeatherSideEffects(ref);

  int? _lastPersistentHourIndex;
  int? _lastPersistentDayIndex;
  bool _followCurrentTime = true;
  bool _channelMigrationRescheduleDone = false;
  bool _shouldScrollToCurrentHour = false;

  /// One AQ backfill per lat/lon when the main cache has no AQI series.
  String? _aqiBackfillKey;

  /// Consumed by the main weather screen after a successful cache load.
  bool takeScrollToCurrentHourRequest() {
    final requested = _shouldScrollToCurrentHour;
    _shouldScrollToCurrentHour = false;
    return requested;
  }

  DateTime get _cacheExpiryThreshold =>
      AppConstants.weatherCacheExpiryThreshold();

  bool get _hasDisplayableForecast => state.mainWeather.hasSeriesData;

  void _setState(MainWeatherState next) {
    if (!ref.mounted) return;
    state = next;
  }

  void _emitUserMessage(String key, {bool isError = false}) {
    if (!ref.mounted) return;
    state = state.copyWith(
      userMessage: MainWeatherUserMessage(key, isError: isError),
      userMessageId: state.userMessageId + 1,
    );
  }

  void clearUserMessage() {
    if (!ref.mounted || state.userMessage == null) return;
    state = state.copyWith(clearUserMessage: true);
  }

  Future<void> _enqueue(Future<void> Function() action) async {
    try {
      await _queue.enqueue(action);
    } on AsyncQueueCancelled {
      // Cancelled after dispose.
    }
  }

  Future<void> setLocation();
  Future<void> _getCurrentLocationImpl({
    bool showLoading = true,
    bool forceLoading = false,
  });
  Future<bool> _getLocationImpl(
    double lat,
    double lon,
    String district,
    String city, {
    required bool showLoading,
  });
  Future<void> _fetchFromGps();
  Future<void> _fetchAndSave(
    double lat,
    double lon,
    String district,
    String city,
  );

  Future<void> _readCacheImpl({bool rescheduleNotifications = false});

  /// Writes the main cache on this notifier's queue so it cannot race a fetch.
  Future<void> writeMainCache(WeatherForecast forecast, GeoPlace location);

  Future<void> refreshPersistentNotification({bool force = false});
  Future<void> _syncForecastNotifications({
    WeatherForecast? cache,
    String? cityLabel,
    bool reschedulePending = false,
  });
  Future<void> replenishForecastNotificationsIfEnabled();

  @override
  MainWeatherState build() {
    ref.onDispose(_queue.cancel);
    fireAndForget(
      Future.microtask(() async {
        try {
          await _init();
        } catch (e, st) {
          debugLogError('MainWeatherNotifier._init', e, st);
        }
      }),
      'MainWeatherNotifier.init',
    );
    return MainWeatherState();
  }

  Future<bool> hasLocationCache() =>
      ref.read(weatherRepositoryProvider).hasLocationCache();

  Future<({String city, String district})?> reverseGeocode(
    double lat,
    double lon, {
    String? languageCode,
  }) => ref
      .read(weatherRepositoryProvider)
      .reverseGeocode(lat, lon, languageCode: languageCode);

  Future<void> _init() async {
    if (!ref.mounted || _queue.isCancelled) return;
    if (await ref.read(connectivityServiceProvider).hasInternet() &&
        await ref.read(weatherRepositoryProvider).isMainWeatherEmpty() &&
        !ref.read(settingsProvider).notifications) {
      if (!ref.mounted || _queue.isCancelled) return;
      await ref.read(notificationServiceProvider).cancelForecastNotifications();
    }
    if (!ref.mounted || _queue.isCancelled) return;
    await setLocation();
  }

  LocationClock _mainClock(WeatherForecast cache) =>
      LocationClock.fromMainWeather(
        cache,
        settingsClockSkewSeconds: ref.read(settingsProvider).clockSkewSeconds,
      );

  void setHourAndDay(int hour, int day) {
    _followCurrentTime = _isCurrentTimeSlot(hour, day);
    _setState(state.copyWith(hourOfDay: hour, dayOfNow: day));
  }

  void syncCurrentTimeIndices() {
    if (!_followCurrentTime || !ref.mounted) return;

    final cache = state.mainWeather;
    final time = cache.time;
    final timeDaily = cache.timeDaily;
    if (time == null ||
        time.isEmpty ||
        timeDaily == null ||
        timeDaily.isEmpty ||
        cache.timezone == null) {
      return;
    }

    final clock = _mainClock(cache);
    final indices = TimeIndexHelper.currentIndices(
      hourly: time,
      daily: timeDaily,
      clock: clock,
    );
    if (indices.hour == state.hourOfDay && indices.day == state.dayOfNow) {
      return;
    }
    _setState(state.copyWith(hourOfDay: indices.hour, dayOfNow: indices.day));
    fireAndForget(
      refreshPersistentNotification(),
      'MainWeatherNotifier.persistent',
    );
  }

  Future<void> _syncForegroundSideEffects() async {
    if (!ref.mounted || _queue.isCancelled) return;
    try {
      await _sideEffects.updateHomeWidgets();
      if (!ref.mounted || _queue.isCancelled) return;
      await refreshPersistentNotification(force: true);
      if (!ref.mounted || _queue.isCancelled) return;
      if (ref.read(settingsProvider).notifications) {
        await replenishForecastNotificationsIfEnabled();
      }
    } catch (e, st) {
      debugLogError('MainWeatherNotifier._syncForegroundSideEffects', e, st);
    }
  }

  bool _isCurrentTimeSlot(int hour, int day) {
    final cache = state.mainWeather;
    final time = cache.time;
    final timeDaily = cache.timeDaily;
    if (time == null ||
        time.isEmpty ||
        timeDaily == null ||
        timeDaily.isEmpty ||
        cache.timezone == null) {
      return false;
    }

    return TimeIndexHelper.isCurrentTimeSlot(
      hourly: time,
      daily: timeDaily,
      clock: _mainClock(cache),
      hourIndex: hour,
      dayIndex: day,
    );
  }
}

/// Stale-while-revalidate: keep showing cache while a refresh runs.
class MainWeatherNotifier extends _MainWeatherNotifierCore
    with
        _MainWeatherNotificationOps,
        _MainWeatherCacheOps,
        _MainWeatherLocationOps,
        _MainWeatherRefreshOps {}
