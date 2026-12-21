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

/// Riverpod provider for [MainWeatherNotifier].
final mainWeatherNotifierProvider =
    NotifierProvider<MainWeatherNotifier, MainWeatherState>(
      MainWeatherNotifier.new,
    );

/// Shared queue, state helpers, and cross-mixin hooks for main-weather mixins.
abstract class _MainWeatherNotifierCore extends Notifier<MainWeatherState> {
  final _queue = AsyncQueue();

  WeatherSideEffects get _sideEffects => WeatherSideEffects(ref);

  int? _lastPersistentHourIndex;
  int? _lastPersistentDayIndex;
  bool _followCurrentTime = true;
  bool _channelMigrationRescheduleDone = false;
  bool _shouldScrollToCurrentHour = false;

  /// Lat/lon key for a one-shot AQ backfill when main cache lacks AQI series.
  String? _aqiBackfillKey;

  /// Consumed by the main weather screen after a successful cache load.
  bool takeScrollToCurrentHourRequest() {
    final requested = _shouldScrollToCurrentHour;
    _shouldScrollToCurrentHour = false;
    return requested;
  }

  /// Timestamp before which cached forecast data is treated as stale.
  DateTime get _cacheExpiryThreshold =>
      AppConstants.weatherCacheExpiryThreshold();

  /// True when [state] already has enough forecast data to render the main screen.
  bool get _hasDisplayableForecast => state.mainWeather.hasSeriesData;

  /// Updates [state] only while this notifier is still mounted.
  void _setState(MainWeatherState next) {
    if (!ref.mounted) return;
    state = next;
  }

  /// Queues a snackbar message for the main weather screen to display.
  void _emitUserMessage(String key, {bool isError = false}) {
    if (!ref.mounted) return;
    state = state.copyWith(
      userMessage: MainWeatherUserMessage(key, isError: isError),
      userMessageId: state.userMessageId + 1,
    );
  }

  /// Clears a consumed user message after the UI shows it.
  void clearUserMessage() {
    if (!ref.mounted || state.userMessage == null) return;
    state = state.copyWith(clearUserMessage: true);
  }

  /// Runs [action] on the queue; ignores [AsyncQueueCancelled] after dispose.
  Future<void> _enqueue(Future<void> Function() action) async {
    try {
      await _queue.enqueue(action);
    } on AsyncQueueCancelled {
      // Provider disposed; skip.
    }
  }

  // Cross-mixin hooks implemented by [_MainWeatherLocationOps].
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

  // Implemented by [_MainWeatherCacheOps].
  Future<void> _readCacheImpl({bool rescheduleNotifications = false});

  // Implemented by [_MainWeatherNotificationOps].
  Future<void> refreshPersistentNotification({bool force = false});
  Future<void> _syncForecastNotifications({
    WeatherForecast? cache,
    String? cityLabel,
    bool reschedulePending = false,
  });
  Future<void> replenishForecastNotificationsIfEnabled();

  /// Initializes default state and schedules location resolution.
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

  /// Whether a primary location cache row exists.
  Future<bool> hasLocationCache() =>
      ref.read(weatherRepositoryProvider).hasLocationCache();

  /// Reverse-geocodes coordinates to city/district labels.
  Future<({String city, String district})?> reverseGeocode(
    double lat,
    double lon, {
    String? languageCode,
  }) => ref
      .read(weatherRepositoryProvider)
      .reverseGeocode(lat, lon, languageCode: languageCode);

  /// Cancels notifications when online and the main weather cache is empty, then resolves location.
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

  /// Updates the selected hourly and daily indices for the detail view.
  void setHourAndDay(int hour, int day) {
    _followCurrentTime = _isCurrentTimeSlot(hour, day);
    _setState(state.copyWith(hourOfDay: hour, dayOfNow: day));
  }

  /// Realigns hour/day indices to the city's current local time.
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

  /// Resume refresh: open Isar only; skip full widget-background path.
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

  /// Whether [hour]/[day] match the city's current local forecast slot.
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

/// Main weather with stale-while-revalidate (no shimmer while cache is displayable).
class MainWeatherNotifier extends _MainWeatherNotifierCore
    with
        _MainWeatherNotificationOps,
        _MainWeatherCacheOps,
        _MainWeatherLocationOps,
        _MainWeatherRefreshOps {}
