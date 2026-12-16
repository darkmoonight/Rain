import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/settings/clock_skew_persistence.dart';
import 'package:rain/core/settings/settings_persistence.dart';
import 'package:rain/core/services/connectivity_service.dart';
import 'package:rain/core/services/network_cache_handler.dart';
import 'package:rain/core/utils/async_queue.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/core/utils/parallel_runner.dart';
import 'package:rain/core/weather/location_timezone_helper.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/features/cities/domain/cities_load_resolver.dart';
import 'package:rain/features/cities/domain/weather_card_validator.dart';
import 'package:rain/features/weather/application/main_cities_sync.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/domain/repositories/cities_repository.dart';

/// One-shot user-facing feedback for the cities tab (shown as a snackbar).
class CitiesUserMessage {
  const CitiesUserMessage(this.key, {this.isError = false});

  /// Slang / `.tr` message key.
  final String key;
  final bool isError;
}

/// Immutable state for the saved-cities list and its load/refresh flags.
class CitiesState {
  const CitiesState({
    this.cards = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.loadError = false,
    this.userMessage,
    this.userMessageId = 0,
  });

  final List<SavedPlace> cards;
  final bool isLoading;
  final bool isRefreshing;
  final bool loadError;

  /// Pending snackbar payload; consumed by the presentation layer.
  final CitiesUserMessage? userMessage;

  /// Monotonic id so identical messages still trigger [ref.listen].
  final int userMessageId;

  /// Returns a copy with selectively replaced cards, loading flags, and error state.
  CitiesState copyWith({
    List<SavedPlace>? cards,
    bool? isLoading,
    bool? isRefreshing,
    bool? loadError,
    CitiesUserMessage? userMessage,
    int? userMessageId,
    bool clearUserMessage = false,
  }) => CitiesState(
    cards: cards ?? this.cards,
    isLoading: isLoading ?? this.isLoading,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    loadError: loadError ?? this.loadError,
    userMessage: clearUserMessage ? null : (userMessage ?? this.userMessage),
    userMessageId: userMessageId ?? this.userMessageId,
  );

  /// Returns the card with [id], or null when it is not in [cards].
  SavedPlace? cardById(int id) => WeatherCardValidator.findById(cards, id);
}

/// Riverpod provider for [CitiesNotifier].
final citiesNotifierProvider = NotifierProvider<CitiesNotifier, CitiesState>(
  CitiesNotifier.new,
);

/// Loads, refreshes, and mutates the user's saved weather cards.
///
/// Uses stale-while-revalidate: cached cards stay visible while a 12-hour
/// background refresh runs. [CitiesState.isLoading] is only meaningful when
/// there is nothing renderable yet; [PlaceList] mirrors that in UI via
/// [shouldShowInitialShimmer].
class CitiesNotifier extends Notifier<CitiesState> {
  final _queue = AsyncQueue();

  static const _refreshConcurrency = 3;

  DateTime get _cacheExpiryThreshold =>
      AppConstants.weatherCacheExpiryThreshold();

  /// Provides access to the cities repository from Riverpod.
  CitiesRepository get _repo => ref.read(citiesRepositoryProvider);

  /// True when [state] already has at least one card that can be rendered.
  bool get _hasDisplayableCards =>
      WeatherCardValidator.filterComplete(state.cards).isNotEmpty;

  /// Updates [state] only while this notifier is still mounted.
  void _setState(CitiesState next) {
    if (!ref.mounted) return;
    state = next;
  }

  /// Queues a snackbar message for the cities screen to display.
  void _emitUserMessage(String key, {bool isError = false}) {
    if (!ref.mounted) return;
    state = state.copyWith(
      userMessage: CitiesUserMessage(key, isError: isError),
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

  /// Loads cache when the list has nothing renderable yet (stale-while-revalidate).
  Future<void> _ensureDisplayableCardsLoaded() async {
    if (!_hasDisplayableCards) {
      await _loadImpl();
    }
  }

  /// Initializes loading state and schedules a cache read before [HomeScreen] refresh.
  @override
  CitiesState build() {
    ref.onDispose(_queue.cancel);
    Future.microtask(loadFromCache);
    return const CitiesState(isLoading: true);
  }

  /// Loads saved cards from local storage into [state].
  Future<void> loadFromCache() => _enqueue(_loadImpl);

  /// Reads cards from the database; DB errors set [loadError] only when cards remain in state.
  Future<void> _loadImpl() async {
    if (!ref.mounted || _queue.isCancelled) return;
    try {
      final fromDb = await _repo.getAllSorted();
      if (!ref.mounted || _queue.isCancelled) return;

      final repairedCards = <SavedPlace>[];
      for (final card in fromDb) {
        final repaired = LocationTimezoneHelper.repairCardTimezone(card);
        if (repaired != null) {
          repairedCards.add(await _repo.updateCard(repaired));
          if (!ref.mounted || _queue.isCancelled) return;
        } else {
          repairedCards.add(card);
        }
      }

      final result = CitiesLoadResolver.resolve(fromDb: repairedCards);
      _setState(
        state.copyWith(cards: result.cards, isLoading: false, loadError: false),
      );
    } catch (error, stackTrace) {
      debugLogError('CitiesNotifier._loadImpl', error, stackTrace);
      _setState(
        state.copyWith(isLoading: false, loadError: state.cards.isNotEmpty),
      );
    }
  }

  /// Returns false and shows a snackbar when the device is offline.
  Future<bool> _requireInternet() async {
    if (await ConnectivityService.hasInternet()) return true;
    if (!ref.mounted) return false;
    _emitUserMessage('no_inter');
    return false;
  }

  /// Runs an online-only action and reloads cards afterward.
  Future<void> _runOnlineAction(
    String context,
    Future<void> Function() action,
  ) async {
    if (!await _requireInternet()) return;
    if (!ref.mounted || _queue.isCancelled) return;
    try {
      await action();
      if (!ref.mounted || _queue.isCancelled) return;
      await _loadImpl();
    } catch (error, stackTrace) {
      debugLogError('CitiesNotifier.$context', error, stackTrace);
      if (ref.mounted) _emitUserMessage('error_occurred', isError: true);
    }
  }

  /// Fetches fresh forecast data for [target] and persists the update.
  Future<void> _fetchAndApplyRemote(
    SavedPlace target, {
    double? latitude,
    double? longitude,
    String? city,
    String? district,
  }) async {
    final lat = latitude ?? target.lat;
    final lon = longitude ?? target.lon;
    final cityName = city ?? target.city;
    final districtName = district ?? target.district;

    if (lat == null ||
        lon == null ||
        cityName == null ||
        districtName == null) {
      throw StateError('SavedPlace ${target.id} is missing location metadata');
    }

    var updated = await _repo.fetchCard(lat, lon, cityName, districtName);
    if (!ref.mounted || _queue.isCancelled) return;

    var base = target;
    if (latitude != null && longitude != null) {
      base = base.copyWith(
        lat: latitude,
        lon: longitude,
        city: city,
        district: district,
      );
    }
    updated = LocationTimezoneHelper.repairCardTimezone(updated) ?? updated;

    await _repo.applyRemoteUpdate(base, updated);
    if (!ref.mounted || _queue.isCancelled) return;
    await persistClockSkew(ref, updated.clockSkewSeconds ?? 0);
  }

  /// Queues a network refresh for expired cards, or all cards when [all] is true.
  Future<void> refresh({bool all = true}) =>
      _enqueue(() => _refreshImpl(all: all));

  /// Refreshes only expired cards when the 12h cache window has passed.
  ///
  /// Used on app start and resume so saved cities keep showing cached forecasts
  /// while a background refresh runs (or times out).
  Future<void> refreshIfStale() => _enqueue(_refreshIfStaleImpl);

  Future<void> _refreshIfStaleImpl() async {
    await _ensureDisplayableCardsLoaded();
    if (!ref.mounted || _queue.isCancelled) return;

    final toUpdate = WeatherCardValidator.filterComplete(
      await _repo.getExpiredSorted(_cacheExpiryThreshold),
    );
    if (!ref.mounted || _queue.isCancelled) return;
    if (toUpdate.isEmpty) return;

    _setState(state.copyWith(isRefreshing: true, loadError: false));
    try {
      await NetworkCacheHandler.fetchOrKeepCache(
        onNetworkFetch: () => _fetchRemoteUpdates(all: false),
        onUseCache: _loadImpl,
      );
    } finally {
      _setState(state.copyWith(isRefreshing: false));
    }
  }

  /// Refreshes expired or all cards from the network, falling back to cache.
  Future<void> _refreshImpl({required bool all}) async {
    // Stale-while-revalidate: keep showing cached cards while the 12h refresh
    // runs (or times out) instead of the full-list shimmer.
    await _ensureDisplayableCardsLoaded();
    if (!ref.mounted || _queue.isCancelled) return;

    _setState(state.copyWith(isRefreshing: true, loadError: false));
    try {
      await NetworkCacheHandler.fetchOrKeepCache(
        onNetworkFetch: () => _fetchRemoteUpdates(all: all),
        onUseCache: _loadImpl,
        onError: () {
          if (all && ref.mounted) {
            _emitUserMessage('error_occurred', isError: true);
          }
        },
      );
    } finally {
      _setState(state.copyWith(isRefreshing: false));
    }
  }

  /// Fetches remote updates for complete cards in parallel, then reloads.
  Future<void> _fetchRemoteUpdates({required bool all}) async {
    final toUpdate = WeatherCardValidator.filterComplete(
      all
          ? await _repo.getAllSorted()
          : await _repo.getExpiredSorted(_cacheExpiryThreshold),
    );
    if (!ref.mounted || _queue.isCancelled) return;

    if (toUpdate.isEmpty) {
      await _loadImpl();
      return;
    }

    final results = await ParallelRunner.mapLimited(
      items: toUpdate,
      concurrency: _refreshConcurrency,
      run: (oldCard) => _updateSingleCard(oldCard),
    );
    if (!ref.mounted || _queue.isCancelled) return;

    await _loadImpl();

    if (results.contains(false) && all && ref.mounted) {
      _emitUserMessage('error_occurred', isError: true);
    }
  }

  /// Updates a single card from the network; returns false on failure.
  Future<bool> _updateSingleCard(SavedPlace oldCard) async {
    try {
      await _fetchAndApplyRemote(oldCard);
      return true;
    } catch (error, stackTrace) {
      debugLogError('CitiesNotifier._updateSingleCard', error, stackTrace);
      return false;
    }
  }

  /// Fetches and saves a new city card at the given coordinates.
  Future<void> addCard(
    double latitude,
    double longitude,
    String city,
    String district,
  ) => _enqueue(
    () => _runOnlineAction('addCard', () async {
      var card = await _repo.fetchCard(latitude, longitude, city, district);
      if (!ref.mounted || _queue.isCancelled) return;
      card = LocationTimezoneHelper.repairCardTimezone(card) ?? card;
      card = await _repo.addCard(card);
      if (!ref.mounted || _queue.isCancelled) return;
      await persistClockSkew(ref, card.clockSkewSeconds ?? 0);
    }),
  );

  /// Re-fetches forecast data after the card's location label or coordinates change.
  Future<void> updateCardLocation(
    SavedPlace card,
    double latitude,
    double longitude,
    String city,
    String district,
  ) => _enqueue(
    () => _runOnlineAction(
      'updateCardLocation',
      () => _fetchAndApplyRemote(
        card,
        latitude: latitude,
        longitude: longitude,
        city: city,
        district: district,
      ),
    ),
  );

  /// Re-fetches and persists fresh forecast data for an existing card.
  Future<void> updateCard(SavedPlace card) => _enqueue(
    () => _runOnlineAction('updateCard', () => _fetchAndApplyRemote(card)),
  );

  /// Removes [card] from storage and reloads the list.
  ///
  /// Optimistic UI update runs inside the queue so concurrent loads cannot
  /// restore the card before the delete is applied.
  Future<void> deleteCard(SavedPlace card) => _enqueue(() async {
    final previousCards = state.cards;
    _setState(
      state.copyWith(
        cards: state.cards.where((c) => c.id != card.id).toList(),
        loadError: false,
      ),
    );
    try {
      await _repo.deleteCard(card);
      if (!ref.mounted || _queue.isCancelled) return;
      final placeId = card.id;
      if (placeId != null &&
          ref.read(settingsProvider).widgetPlaceId == placeId) {
        await ref.read(widgetSettingsServiceProvider).updateWidgetPlaceId(null);
      }
      if (!ref.mounted || _queue.isCancelled) return;
      await _loadImpl();
    } catch (error, stackTrace) {
      debugLogError('CitiesNotifier.deleteCard', error, stackTrace);
      _setState(state.copyWith(cards: previousCards, loadError: false));
      rethrow;
    }
  });

  /// Persists a new card order after drag-and-drop reordering.
  ///
  /// When the top city changes, promotes it to the main Weather tab cache and
  /// disables GPS location mode so a later refresh does not overwrite it.
  Future<void> reorder(int oldIndex, int newIndex) => _enqueue(() async {
    final previousTopId = state.cards.isEmpty ? null : state.cards.first.id;
    await _repo.reorder(oldIndex, newIndex);
    if (!ref.mounted || _queue.isCancelled) return;
    await _loadImpl();
    if (!ref.mounted || _queue.isCancelled) return;
    final newTop = state.cards.isEmpty ? null : state.cards.first;
    if (newTop != null &&
        newTop.id != previousTopId &&
        newTop.lat != null &&
        newTop.lon != null) {
      await _promoteToMain(newTop);
    }
  });

  /// Writes [place] into the main weather + location cache and refreshes UI.
  Future<void> _promoteToMain(SavedPlace place) async {
    await ref.read(mainCitiesSyncProvider).promotePlaceToMain(place);
  }

  /// Upserts the main location as the list-top (home) city card.
  ///
  /// Matches an existing card by lat/lon. When [createIfMissing] is false and
  /// there is no match, updates the current top card if the list is non-empty
  /// (GPS refresh); otherwise no-ops. Pass [disableGps] after a manual city
  /// pick so GPS mode cannot overwrite main on the next refresh.
  Future<void> upsertDefaultFromMain({
    WeatherForecast? forecast,
    GeoPlace? location,
    bool disableGps = false,
    bool createIfMissing = true,
  }) => _enqueue(
    () => _upsertDefaultFromMainImpl(
      forecast: forecast,
      location: location,
      disableGps: disableGps,
      createIfMissing: createIfMissing,
    ),
  );

  Future<void> _upsertDefaultFromMainImpl({
    WeatherForecast? forecast,
    GeoPlace? location,
    required bool disableGps,
    required bool createIfMissing,
  }) async {
    if (disableGps && ref.read(settingsProvider).location) {
      await persistSettings(ref, (s) => s.copyWith(location: false));
      if (!ref.mounted || _queue.isCancelled) return;
    }

    var weather = forecast;
    var place = location;
    if (weather == null || place == null) {
      final cached = await ref.read(weatherRepositoryProvider).readCache();
      if (!ref.mounted || _queue.isCancelled) return;
      weather ??= cached.weather;
      place ??= cached.location;
    }
    if (weather == null ||
        place == null ||
        place.lat == null ||
        place.lon == null) {
      return;
    }

    await _ensureDisplayableCardsLoaded();
    if (!ref.mounted || _queue.isCancelled) return;

    final match = _matchByCoordinates(state.cards, place.lat!, place.lon!);
    late final SavedPlace toSave;
    if (match != null) {
      toSave =
          DomainMapper.mergeSavedPlaceForecast(
            match,
            SavedPlace.fromForecastAndPlace(weather, place),
          ).copyWith(
            lat: place.lat,
            lon: place.lon,
            city: place.city,
            district: place.district,
          );
    } else if (createIfMissing) {
      toSave = SavedPlace.fromForecastAndPlace(weather, place);
    } else if (state.cards.isNotEmpty) {
      // GPS background refresh: keep a single top "current location" card.
      final top = state.cards.first;
      toSave =
          DomainMapper.mergeSavedPlaceForecast(
            top,
            SavedPlace.fromForecastAndPlace(weather, place),
          ).copyWith(
            lat: place.lat,
            lon: place.lon,
            city: place.city,
            district: place.district,
          );
    } else {
      return;
    }

    await _repo.upsertAtFront(toSave);
    if (!ref.mounted || _queue.isCancelled) return;
    await _loadImpl();
  }

  /// Returns the first card with the same coordinates as [lat]/[lon], if any.
  static SavedPlace? _matchByCoordinates(
    List<SavedPlace> cards,
    double lat,
    double lon,
  ) {
    for (final card in cards) {
      if (GeoCoordinates.same(card.lat, card.lon, lat, lon)) return card;
    }
    return null;
  }
}
