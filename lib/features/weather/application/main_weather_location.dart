part of 'main_weather_notifier.dart';

mixin _MainWeatherLocationOps on _MainWeatherNotifierCore {
  /// Chooses GPS, cached, or remote fetch based on settings, cache age, and connectivity.
  @override
  Future<void> setLocation() => _enqueue(_setLocationImpl);

  Future<void> _setLocationImpl() async {
    final settings = ref.read(settingsProvider);
    if (settings.location) {
      await _getCurrentLocationImpl();
      return;
    }

    final cached = await ref.read(weatherRepositoryProvider).readCache();
    final loc = cached.location;
    if (cached.weather == null || loc == null) {
      await _readCacheImpl();
      return;
    }

    final repo = ref.read(weatherRepositoryProvider);
    if (loc.lat == null || loc.lon == null) {
      await _readCacheImpl();
      return;
    }
    if (await repo.isCacheExpired(_cacheExpiryThreshold)) {
      await _readCacheImpl();
      await _getLocationImpl(
        loc.lat!,
        loc.lon!,
        loc.district ?? '',
        loc.city ?? '',
        showLoading: !_hasDisplayableForecast,
      );
    } else {
      await _readCacheImpl();
    }
  }

  /// Fetches weather from GPS when online and location is enabled; otherwise shows a snackbar and loads cache.
  ///
  /// Pass [forceLoading] when switching to GPS so the main tab shows a loader
  /// instead of the previous manual city's forecast.
  Future<void> getCurrentLocation({
    bool showLoading = true,
    bool forceLoading = false,
  }) => _enqueue(
    () => _getCurrentLocationImpl(
      showLoading: showLoading,
      forceLoading: forceLoading,
      // Explicit GPS actions (settings toggle / geo button) may create a card.
      createCitiesCard: true,
    ),
  );

  @override
  Future<void> _getCurrentLocationImpl({
    bool showLoading = true,
    bool forceLoading = false,
    bool createCitiesCard = false,
  }) async {
    if (!ref.mounted || _queue.isCancelled) return;
    if (showLoading && (!_hasDisplayableForecast || forceLoading)) {
      _setState(state.copyWith(isLoading: true));
    }
    if (!await ref.read(connectivityServiceProvider).hasInternet()) {
      if (ref.mounted) _emitUserMessage('no_inter');
      await _readCacheImpl();
      return;
    }
    if (!ref.mounted || _queue.isCancelled) return;
    final locationService = ref.read(locationServiceProvider);
    if (!await locationService.isServiceEnabled()) {
      if (ref.mounted) _emitUserMessage('no_location');
      await _readCacheImpl();
      return;
    }
    if (!ref.mounted || _queue.isCancelled) return;
    try {
      await NetworkCacheHandler.fetchOrKeepCache(
        hasInternet: () => ref.read(connectivityServiceProvider).hasInternet(),
        onNetworkFetch: () => _fetchFromGps(createCitiesCard: createCitiesCard),
        onUseCache: _readCacheImpl,
        onError: () {
          if (ref.mounted) _emitUserMessage('error_occurred', isError: true);
        },
      );
    } finally {
      if (ref.mounted && state.isLoading) {
        await _readCacheImpl();
      }
    }
  }

  /// Fetches weather for coordinates; returns whether the cache was updated.
  Future<bool> getLocation(
    double latitude,
    double longitude,
    String district,
    String locality, {
    bool showLoading = true,
  }) async {
    var saved = false;
    await _enqueue(() async {
      saved = await _getLocationImpl(
        latitude,
        longitude,
        district,
        locality,
        showLoading: showLoading,
      );
    });
    return saved;
  }

  @override
  Future<bool> _getLocationImpl(
    double latitude,
    double longitude,
    String district,
    String locality, {
    bool showLoading = true,
  }) async {
    if (!ref.mounted || _queue.isCancelled) return false;
    if (showLoading && !_hasDisplayableForecast) {
      _setState(state.copyWith(isLoading: true));
    }
    try {
      // Skip connectivity probe; request deadline decides success.
      return await NetworkCacheHandler.fetchOrKeepCache(
        hasInternet: () async => true,
        onNetworkFetch: () =>
            _fetchAndSave(latitude, longitude, district, locality),
        onUseCache: _readCacheImpl,
        onError: () {
          if (ref.mounted) _emitUserMessage('error_occurred', isError: true);
        },
      );
    } finally {
      if (ref.mounted && state.isLoading) {
        await _readCacheImpl();
      }
    }
  }

  /// Resolves the current GPS position and persists its forecast.
  @override
  Future<void> _fetchFromGps({bool createCitiesCard = false}) async {
    if (!ref.mounted || _queue.isCancelled) return;
    try {
      final place = await ref
          .read(locationServiceProvider)
          .getCurrentPlace(resolveLabels: _reverseGeocodeLabels);
      if (!ref.mounted || _queue.isCancelled) return;
      if (place == null) {
        _emitUserMessage('location_not_found');
        await _readCacheImpl();
        return;
      }
      await _fetchAndSave(
        place.lat,
        place.lon,
        place.district,
        place.city,
        syncCities: true,
        createCitiesCard: createCitiesCard,
      );
    } on LocationPermissionFailure catch (e) {
      if (ref.mounted) _emitUserMessage(e.messageKey, isError: true);
      await _readCacheImpl();
    }
  }

  Future<({String city, String district})?> _reverseGeocodeLabels(
    double lat,
    double lon,
  ) async {
    final languageCode = ref.read(localeProvider).languageCode;
    return ref
        .read(weatherRepositoryProvider)
        .reverseGeocode(lat, lon, languageCode: languageCode);
  }

  /// Fetches remote data, writes cache, and reloads local state.
  @override
  Future<void> _fetchAndSave(
    double lat,
    double lon,
    String district,
    String city, {
    bool syncCities = false,
    bool createCitiesCard = false,
  }) async {
    if (!ref.mounted || _queue.isCancelled) return;
    final resolvedLabels = await _resolveMissingLabels(
      lat,
      lon,
      city,
      district,
    );
    if (!ref.mounted || _queue.isCancelled) return;
    _aqiBackfillKey = null;
    var weather = await ref
        .read(weatherRepositoryProvider)
        .fetchWeather(lat, lon);
    if (!ref.mounted || _queue.isCancelled) return;
    final previous = await ref.read(weatherRepositoryProvider).readCache();
    if (!ref.mounted || _queue.isCancelled) return;
    weather = AqiSeries.preserveForecast(weather, previous.weather);
    weather = weather.copyWith(
      timezone: LocationTimezoneHelper.resolve(
        cached: weather.timezone,
        lat: lat,
        lon: lon,
      ),
    );
    final location = GeoPlace(
      lat: lat,
      lon: lon,
      city: resolvedLabels.city,
      district: resolvedLabels.district,
    );
    await ref.read(weatherRepositoryProvider).writeCache(weather, location);
    if (!ref.mounted || _queue.isCancelled) return;
    if (!AqiSeries.hasForecastSeries(weather)) {
      final filled = await ref
          .read(weatherRepositoryProvider)
          .backfillMainAirQuality(lat, lon);
      if (!ref.mounted || _queue.isCancelled) return;
      if (filled != null) weather = filled;
    }
    await persistClockSkew(ref, weather.clockSkewSeconds ?? 0);
    if (!ref.mounted || _queue.isCancelled) return;
    await syncBootstrapLocationCache(ref, location);
    refreshAppRouterFromRef(ref);
    await _readCacheImpl(rescheduleNotifications: true);
    if (!ref.mounted || _queue.isCancelled) return;
    // Only GPS paths pass [syncCities]; manual city pick syncs from UI.
    if (syncCities) {
      await ref
          .read(mainCitiesSyncProvider)
          .syncCitiesAfterGpsWrite(
            forecast: weather,
            location: location,
            createCitiesCard: createCitiesCard,
          );
    }
  }

  /// Fills missing city or district labels via reverse geocoding when needed.
  Future<({String city, String district})> _resolveMissingLabels(
    double lat,
    double lon,
    String city,
    String district,
  ) async {
    if (hasNonEmptyLocationText(city) || hasNonEmptyLocationText(district)) {
      return (city: city, district: district);
    }

    final labels = await _reverseGeocodeLabels(lat, lon);
    if (labels == null) {
      return (city: city, district: district);
    }

    return (
      city: hasNonEmptyLocationText(labels.city) ? labels.city : city,
      district: hasNonEmptyLocationText(labels.district)
          ? labels.district
          : district,
    );
  }
}
