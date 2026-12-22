part of 'main_weather_notifier.dart';

mixin _MainWeatherCacheOps on _MainWeatherNotifierCore {
  /// Refetches when cached values look like Fahrenheit; false [rescheduleNotifications] only tops up missing alarm slots.
  Future<void> readCache({bool rescheduleNotifications = false}) => _enqueue(
    () => _readCacheImpl(rescheduleNotifications: rescheduleNotifications),
  );

  @override
  Future<void> writeMainCache(WeatherForecast forecast, GeoPlace location) =>
      _enqueue(() async {
        if (!ref.mounted || _queue.isCancelled) return;
        await ref
            .read(weatherRepositoryProvider)
            .writeCache(forecast, location);
      });

  @override
  Future<void> _readCacheImpl({bool rescheduleNotifications = false}) async {
    if (!ref.mounted || _queue.isCancelled) return;
    final cached = await ref.read(weatherRepositoryProvider).readCache();
    if (!ref.mounted || _queue.isCancelled) return;
    if (cached.weather == null || cached.location == null) {
      _setState(state.copyWith(isLoading: false));
      return;
    }

    final weatherOrNull = cached.weather;
    final location = cached.location;
    if (weatherOrNull == null || location == null) {
      _setState(state.copyWith(isLoading: false));
      return;
    }
    var weather = weatherOrNull;
    final repairedTimezone = LocationTimezoneHelper.resolve(
      cached: weather.timezone,
      lat: location.lat,
      lon: location.lon,
    );
    if (weather.timezone != repairedTimezone) {
      weather = weather.copyWith(timezone: repairedTimezone);
      await ref.read(weatherRepositoryProvider).writeCache(weather, location);
      if (!ref.mounted || _queue.isCancelled) return;
    }

    if (WeatherCacheValidator.isLikelyFahrenheit(weather) &&
        await ref.read(connectivityServiceProvider).hasInternet()) {
      if (!ref.mounted || _queue.isCancelled) return;
      if (location.lat != null && location.lon != null) {
        try {
          await _fetchAndSave(
            location.lat!,
            location.lon!,
            location.district ?? '',
            location.city ?? '',
          );
          return;
        } catch (e, st) {
          debugLogError('MainWeatherCache.fahrenheitRefetch', e, st);
        }
      }
    }

    if (!ref.mounted || _queue.isCancelled) return;
    final hourly = weather.time;
    final daily = weather.timeDaily;
    if (hourly == null || hourly.isEmpty || daily == null || daily.isEmpty) {
      _setState(state.copyWith(isLoading: false));
      return;
    }
    final clock = _mainClock(weather);
    final indices = TimeIndexHelper.currentIndices(
      hourly: hourly,
      daily: daily,
      clock: clock,
    );
    if (Platform.isAndroid) {
      fireAndForget(
        ensureWidgetBackgroundTaskScheduled(),
        'MainWeatherCache.widgetSchedule',
      );
    }
    _followCurrentTime = true;
    _shouldScrollToCurrentHour = true;
    _setState(
      state.copyWith(
        isLoading: false,
        mainWeather: weather,
        location: location,
        hourOfDay: indices.hour,
        dayOfNow: indices.day,
      ),
    );
    if (!ref.mounted) return;
    _scheduleAqiBackfillIfNeeded(weather, location);
    fireAndForget(
      syncBootstrapLocationCache(ref, location),
      'MainWeatherCache.location',
    );
    // Keep widget and notification sync off the UI thread.
    fireAndForget(_sideEffects.updateHomeWidgets(), 'MainWeatherCache.widgets');
    final settings = ref.read(settingsProvider);
    if (settings.notifications) {
      final bootstrap = ref.read(bootstrapProvider);
      final migrateReschedule =
          bootstrap.rescheduleForecastNotifications &&
          !_channelMigrationRescheduleDone;
      if (migrateReschedule) _channelMigrationRescheduleDone = true;

      fireAndForget(
        _syncForecastNotifications(
          cache: weather,
          cityLabel: location.displayLabel,
          reschedulePending: rescheduleNotifications || migrateReschedule,
        ),
        'MainWeatherCache.notifications',
      );
    }
    if (Platform.isAndroid) {
      fireAndForget(
        refreshPersistentNotification(force: true),
        'MainWeatherCache.persistent',
      );
    }
  }

  /// One background AQ fetch per lat/lon when the main cache has no AQI series.
  void _scheduleAqiBackfillIfNeeded(
    WeatherForecast weather,
    GeoPlace location,
  ) {
    final lat = location.lat;
    final lon = location.lon;
    if (lat == null || lon == null) return;
    if (AqiSeries.hasForecastSeries(weather)) return;

    final key = '$lat,$lon';
    if (_aqiBackfillKey == key) return;
    _aqiBackfillKey = key;
    fireAndForget(
      _backfillMainAirQuality(lat, lon),
      'MainWeatherCache.aqiBackfill',
    );
  }

  Future<void> _backfillMainAirQuality(double lat, double lon) async {
    try {
      final updated = await ref
          .read(weatherRepositoryProvider)
          .backfillMainAirQuality(lat, lon);
      if (updated == null || !ref.mounted || _queue.isCancelled) return;
      if (!AqiSeries.hasForecastSeries(updated)) return;

      final loc = state.location;
      if (!GeoCoordinates.same(loc.lat, loc.lon, lat, lon)) return;

      _setState(state.copyWith(mainWeather: updated));
    } catch (e, st) {
      debugLogError('MainWeatherNotifier._backfillMainAirQuality', e, st);
    }
  }
}
