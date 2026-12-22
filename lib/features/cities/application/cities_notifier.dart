import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/settings/clock_skew_persistence.dart';
import 'package:rain/core/settings/settings_persistence.dart';
import 'package:rain/core/services/network_cache_handler.dart';
import 'package:rain/core/utils/async_queue.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/core/utils/parallel_runner.dart';
import 'package:rain/core/weather/location_timezone_helper.dart';
import 'package:rain/domain/services/cities_load_resolver.dart';
import 'package:rain/domain/services/weather_card_validator.dart';
import 'package:rain/features/weather/application/main_cities_sync.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/domain/repositories/cities_repository.dart';

class CitiesUserMessage {
  const CitiesUserMessage(this.key, {this.isError = false});

  final String key;
  final bool isError;
}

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

  final CitiesUserMessage? userMessage;

  /// Monotonic id so identical messages still trigger [ref.listen].
  final int userMessageId;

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

  SavedPlace? cardById(int id) => WeatherCardValidator.findById(cards, id);
}

final citiesNotifierProvider = NotifierProvider<CitiesNotifier, CitiesState>(
  CitiesNotifier.new,
);

/// Stale-while-revalidate cache for saved weather cards.
class CitiesNotifier extends Notifier<CitiesState> {
  final _queue = AsyncQueue();

  static const _refreshConcurrency = 3;

  DateTime get _cacheExpiryThreshold =>
      AppConstants.weatherCacheExpiryThreshold();

  CitiesRepository get _repo => ref.read(citiesRepositoryProvider);

  bool get _hasDisplayableCards =>
      WeatherCardValidator.filterComplete(state.cards).isNotEmpty;

  void _setState(CitiesState next) {
    if (!ref.mounted) return;
    state = next;
  }

  void _emitUserMessage(String key, {bool isError = false}) {
    if (!ref.mounted) return;
    state = state.copyWith(
      userMessage: CitiesUserMessage(key, isError: isError),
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

  Future<bool> _enqueueResult(Future<bool> Function() action) async {
    try {
      return await _queue.enqueue(action);
    } on AsyncQueueCancelled {
      return false;
    }
  }

  Future<void> _ensureDisplayableCardsLoaded() async {
    if (!_hasDisplayableCards) {
      await _loadImpl();
    }
  }

  @override
  CitiesState build() {
    ref.onDispose(_queue.cancel);
    Future.microtask(loadFromCache);
    return const CitiesState(isLoading: true);
  }

  Future<void> loadFromCache() => _enqueue(_loadImpl);

  /// Database errors set [loadError] only when cards remain in state.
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

  Future<bool> _requireInternet({bool notify = true}) async {
    if (await ref.read(connectivityServiceProvider).hasInternet()) return true;
    if (!ref.mounted) return false;
    if (notify) _emitUserMessage('no_inter');
    return false;
  }

  Future<bool> _runOnlineAction(
    String context,
    Future<void> Function() action, {
    bool notify = true,
  }) async {
    if (!await _requireInternet(notify: notify)) return false;
    if (!ref.mounted || _queue.isCancelled) return false;
    try {
      await action();
      if (!ref.mounted || _queue.isCancelled) return false;
      await _loadImpl();
      return true;
    } catch (error, stackTrace) {
      debugLogError('CitiesNotifier.$context', error, stackTrace);
      if (notify && ref.mounted) {
        _emitUserMessage('error_occurred', isError: true);
      }
      return false;
    }
  }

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

  Future<void> refresh({bool all = true}) =>
      _enqueue(() => _refreshImpl(all: all));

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
        hasInternet: () => ref.read(connectivityServiceProvider).hasInternet(),
        onNetworkFetch: () => _fetchRemoteUpdates(all: false),
        onUseCache: _loadImpl,
        onOffline: () {
          if (ref.mounted) _emitUserMessage('no_inter', isError: true);
        },
        onError: () {
          if (ref.mounted) _emitUserMessage('error_occurred', isError: true);
        },
      );
    } finally {
      _setState(state.copyWith(isRefreshing: false));
    }
  }

  Future<void> _refreshImpl({required bool all}) async {
    await _ensureDisplayableCardsLoaded();
    if (!ref.mounted || _queue.isCancelled) return;

    _setState(state.copyWith(isRefreshing: true, loadError: false));
    try {
      await NetworkCacheHandler.fetchOrKeepCache(
        hasInternet: () => ref.read(connectivityServiceProvider).hasInternet(),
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

  Future<bool> _updateSingleCard(SavedPlace oldCard) async {
    try {
      await _fetchAndApplyRemote(oldCard);
      return true;
    } catch (error, stackTrace) {
      debugLogError('CitiesNotifier._updateSingleCard', error, stackTrace);
      return false;
    }
  }

  Future<bool> addCard(
    double latitude,
    double longitude,
    String city,
    String district,
  ) => _enqueueResult(
    () => _runOnlineAction('addCard', () async {
      var card = await _repo.fetchCard(latitude, longitude, city, district);
      if (!ref.mounted || _queue.isCancelled) return;
      card = LocationTimezoneHelper.repairCardTimezone(card) ?? card;
      card = await _repo.addCard(card);
      if (!ref.mounted || _queue.isCancelled) return;
      await persistClockSkew(ref, card.clockSkewSeconds ?? 0);
    }, notify: false),
  );

  Future<bool> editCard(
    SavedPlace card,
    double latitude,
    double longitude,
    String city,
    String district,
  ) => updateCardLocation(card, latitude, longitude, city, district);

  Future<bool> updateCardLocation(
    SavedPlace card,
    double latitude,
    double longitude,
    String city,
    String district,
  ) => _enqueueResult(
    () => _runOnlineAction(
      'updateCardLocation',
      () => _fetchAndApplyRemote(
        card,
        latitude: latitude,
        longitude: longitude,
        city: city,
        district: district,
      ),
      notify: false,
    ),
  );

  Future<void> updateCard(SavedPlace card) => _enqueue(() async {
    await _runOnlineAction('updateCard', () => _fetchAndApplyRemote(card));
  });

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

  /// Reorders cards; promotes new top to main and disables GPS.
  Future<void> reorder(int oldIndex, int newIndex) async {
    SavedPlace? toPromote;
    await _enqueue(() async {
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
        toPromote = newTop;
      }
    });
    final place = toPromote;
    if (place != null) await _promoteToMain(place);
  }

  Future<void> _promoteToMain(SavedPlace place) async {
    await ref.read(mainCitiesSyncProvider).promotePlaceToMain(place);
  }

  /// Matches an existing card by lat/lon before upserting the list-top card.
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
      toSave = match
          .mergeForecast(SavedPlace.fromForecastAndPlace(weather, place))
          .copyWith(
            lat: place.lat,
            lon: place.lon,
            city: place.city,
            district: place.district,
          );
    } else if (createIfMissing) {
      toSave = SavedPlace.fromForecastAndPlace(weather, place);
    } else if (state.cards.isNotEmpty) {
      // GPS refresh keeps a single top current-location card.
      final top = state.cards.first;
      toSave = top
          .mergeForecast(SavedPlace.fromForecastAndPlace(weather, place))
          .copyWith(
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
