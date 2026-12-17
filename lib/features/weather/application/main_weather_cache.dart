part of 'main_weather_notifier.dart';

mixin _MainWeatherCacheOps on _MainWeatherNotifierCore {
  /// Loads cached forecast into state, refreshes widgets/notifications, and may
  /// re-fetch when cache values look like Fahrenheit.
  ///
  /// Pass [rescheduleNotifications] after a network fetch so pending alarms pick
  /// up new forecast text; routine loads top up missing slots only.
  Future<void> readCache({bool rescheduleNotifications = false}) => _enqueue(
    () => _readCacheImpl(rescheduleNotifications: rescheduleNotifications),
  );

  @override
  Future<void> _readCacheImpl({bool rescheduleNotifications = false}) async {
    if (!ref.mounted || _queue.isCancelled) return;
    final cached = await ref.read(weatherRepositoryProvider).readCache();
    if (!ref.mounted || _queue.isCancelled) return;
    if (cached.weather == null || cached.location == null) {
      _setState(state.copyWith(isLoading: false));
      return;
    }

    var weather = cached.weather!;
    final location = cached.location!;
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
        await ConnectivityService.hasInternet()) {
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
        } catch (_) {
          // Keep showing the legacy cache when the migration fetch fails.
        }
      }
    }

    if (!ref.mounted || _queue.isCancelled) return;
    final clock = _mainClock(weather);
    final indices = TimeIndexHelper.currentIndices(
      hourly: weather.time!,
      daily: weather.timeDaily!,
      clock: clock,
    );
    if (Platform.isAndroid) {
      unawaited(ensureWidgetBackgroundTaskScheduled());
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
    syncBootstrapLocationCache(ref, location);
    // Widget and notification sync can load many assets; keep off the UI thread.
    unawaited(_sideEffects.updateHomeWidgets());
    final settings = ref.read(settingsProvider);
    if (settings.notifications) {
      final bootstrap = ref.read(bootstrapProvider);
      final migrateReschedule =
          bootstrap.rescheduleForecastNotifications &&
          !_channelMigrationRescheduleDone;
      if (migrateReschedule) _channelMigrationRescheduleDone = true;

      unawaited(
        _syncForecastNotifications(
          cache: weather,
          cityLabel: location.displayLabel,
          reschedulePending: rescheduleNotifications || migrateReschedule,
        ),
      );
    }
    if (Platform.isAndroid) {
      unawaited(refreshPersistentNotification(force: true));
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
    unawaited(_backfillMainAirQuality(lat, lon));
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
