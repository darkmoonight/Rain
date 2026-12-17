part of 'main_weather_notifier.dart';

mixin _MainWeatherNotificationOps on _MainWeatherNotifierCore {
  /// Updates the ongoing notification when the hourly slot changes or [force] is set.
  @override
  Future<void> refreshPersistentNotification({bool force = false}) async {
    if (!Platform.isAndroid) return;

    final settings = ref.read(settingsProvider);
    if (!settings.persistentNotification) {
      _lastPersistentHourIndex = null;
      _lastPersistentDayIndex = null;
      return;
    }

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
    final hour = TimeIndexHelper.getTime(time, clock);
    final day = TimeIndexHelper.getDay(timeDaily, clock);
    if (!force &&
        hour == _lastPersistentHourIndex &&
        day == _lastPersistentDayIndex) {
      return;
    }

    _lastPersistentHourIndex = hour;
    _lastPersistentDayIndex = day;

    await _sideEffects.updatePersistentNotification(
      cache: cache,
      cityLabel: state.locationLabel,
      enabled: true,
    );
  }

  Future<void> rebuildNotificationContentFromCache() async {
    if (!Platform.isAndroid) return;
    await rescheduleNotificationsIfEnabled();
    await refreshPersistentNotification(force: true);
  }

  Future<void> rescheduleNotificationsIfEnabled() async {
    if (!Platform.isAndroid) return;

    final inMemory = state.mainWeather;
    final hasInMemoryCache = inMemory.time != null && inMemory.time!.isNotEmpty;
    final cached = hasInMemoryCache
        ? (weather: inMemory, location: state.location)
        : await ref.read(weatherRepositoryProvider).readCache();

    await _syncForecastNotifications(
      cache: cached.weather,
      cityLabel: cached.location?.displayLabel,
      reschedulePending: true,
    );
  }

  /// Schedules or replans forecast alarms from cache.
  ///
  /// [reschedulePending] is false on routine [readCache] (top-up missing slots);
  /// true when notification settings change ([rescheduleForWeather]).
  @override
  Future<void> _syncForecastNotifications({
    WeatherForecast? cache,
    String? cityLabel,
    bool reschedulePending = false,
  }) async {
    final settings = ref.read(settingsProvider);
    await _sideEffects.syncForecastNotifications(
      cache: cache ?? state.mainWeather,
      cityLabel: cityLabel ?? state.locationLabel,
      notificationsEnabled: settings.notifications,
      reschedulePending: reschedulePending,
    );
  }

  @override
  Future<void> replenishForecastNotificationsIfEnabled() async {
    if (!Platform.isAndroid) return;

    final inMemory = state.mainWeather;
    final hasInMemoryCache = inMemory.time != null && inMemory.time!.isNotEmpty;
    final cached = hasInMemoryCache
        ? (weather: inMemory, location: state.location)
        : await ref.read(weatherRepositoryProvider).readCache();

    await _syncForecastNotifications(
      cache: cached.weather,
      cityLabel: cached.location?.displayLabel,
      reschedulePending: false,
    );
  }
}
