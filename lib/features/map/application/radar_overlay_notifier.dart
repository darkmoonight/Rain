import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/fire_and_forget.dart';
import 'package:rain/domain/entities/radar.dart';
import 'package:rain/domain/repositories/radar_repository.dart';
import 'package:rain/features/map/application/radar_live_updates.dart';
import 'package:rain/features/map/application/radar_overlay_state.dart';
import 'package:rain/features/map/application/radar_prefs_persister.dart';

/// Newer bbox requests supersede older in-flight ones.
class _BboxRequestGate {
  RadarCancelToken? token;
  int requestId = 0;

  (RadarCancelToken, int) begin() {
    token?.cancel('superseded');
    final next = RadarCancelToken();
    token = next;
    return (next, ++requestId);
  }

  void cancel(String reason) {
    token?.cancel(reason);
    token = null;
  }

  bool isCurrent(int id) => id == requestId;
}

class RadarOverlayNotifier extends Notifier<RadarOverlayState> {
  Timer? _autoplayTimer;
  Timer? _viewportDebounce;
  RadarBbox? _lastViewportBbox;
  final _alertsGate = _BboxRequestGate();
  final _lightningGate = _BboxRequestGate();
  final _cellsGate = _BboxRequestGate();
  RadarLiveUpdates? _live;
  late final RadarPrefsPersister _prefs = RadarPrefsPersister(ref);
  bool _paused = false;

  @override
  RadarOverlayState build() {
    ref.onDispose(() {
      _autoplayTimer?.cancel();
      _viewportDebounce?.cancel();
      _cancelBboxRequests('disposed');
      _live?.stop();
      _live = null;
    });

    // Cold start keeps the stack off while style prefs still apply.
    final settings = ref.read(settingsProvider);
    final colorId = settings.radarColorSchemeId <= 0
        ? AppConstants.libreWxrRadarColorSchemeId
        : settings.radarColorSchemeId;
    return RadarOverlayState(
      colorSchemeId: colorId,
      smooth: settings.radarSmooth,
      snow: settings.radarSnow,
    );
  }

  RadarRepository get _radar => ref.read(radarRepositoryProvider);

  void _cancelBboxRequests(String reason) {
    _alertsGate.cancel(reason);
    _lightningGate.cancel(reason);
    _cellsGate.cancel(reason);
  }

  Future<void> _persistPrefs({required bool includeOverlays}) =>
      _prefs.persist(state, includeOverlays: includeOverlays);

  /// Layer state is kept because this notifier is not auto-disposed.
  void pause() {
    _paused = true;
    _stopAutoplay();
    _viewportDebounce?.cancel();
    _stopLiveUpdates();
  }

  void resume() {
    if (!_paused) return;
    _paused = false;
    _syncLiveUpdates();
    if (state.autoplay) setAutoplay(true);
  }

  void _syncLiveUpdates() {
    if (_paused) return;
    if (state.needsLiveUpdates) {
      _ensureLiveUpdates();
    } else {
      _stopLiveUpdates();
    }
  }

  /// Restores saved overlays when starting from idle.
  Future<void> setEnabled(bool enabled) async {
    if (!enabled) {
      _stopAutoplay();
      state = state.copyWith(enabled: false, autoplay: false, clearError: true);
      await _persistPrefs(includeOverlays: true);
      _syncLiveUpdates();
      return;
    }
    final prefs = ref.read(settingsProvider);
    final wasIdle = state.stackIdle;
    state = state.copyWith(
      enabled: true,
      showArrows: wasIdle ? prefs.radarArrows : state.showArrows,
      showCells: wasIdle ? prefs.radarCells : state.showCells,
      showLightning: wasIdle ? prefs.radarLightning : state.showLightning,
      showAlerts: wasIdle ? prefs.radarAlerts : state.showAlerts,
      showSatellite: wasIdle ? prefs.radarSatellite : state.showSatellite,
      showCoverage: wasIdle ? prefs.radarCoverage : state.showCoverage,
      clearError: true,
    );
    await _persistPrefs(includeOverlays: true);
    await refresh(force: true);
    if (!ref.mounted || !state.enabled) return;
    _syncLiveUpdates();
    if (wasIdle && prefs.radarAutoplay) {
      setAutoplay(true);
    }
  }

  /// Persists overlay prefs before clearing the stack.
  Future<void> shutdownStack() async {
    if (state.stackIdle) return;
    _stopAutoplay();
    await _persistPrefs(includeOverlays: true);
    _cancelBboxRequests('stack disabled');
    state = state.copyWith(
      enabled: false,
      autoplay: false,
      showArrows: false,
      showCells: false,
      showLightning: false,
      showAlerts: false,
      showSatellite: false,
      showCoverage: false,
      alertsLoading: false,
      clearError: true,
      clearAlerts: true,
      clearLightning: true,
      clearStormCells: true,
    );
    _syncLiveUpdates();
  }

  Future<void> toggle() {
    if (!state.stackIdle) return shutdownStack();
    return setEnabled(true);
  }

  void selectFrame(int index) {
    if (state.usesSatelliteTimeline) {
      if (state.satelliteFrames.isEmpty) return;
      final wasAutoplay = state.autoplay;
      _stopAutoplay();
      state = state.copyWith(
        selectedSatelliteIndex: index.clamp(
          0,
          state.satelliteFrames.length - 1,
        ),
        autoplay: false,
      );
      if (wasAutoplay) {
        fireAndForget(
          _persistPrefs(includeOverlays: true),
          'RadarOverlayNotifier.persist',
        );
      }
      return;
    }
    if (state.frames.isEmpty) return;
    final wasAutoplay = state.autoplay;
    _stopAutoplay();
    state = state.copyWith(
      selectedIndex: index.clamp(0, state.frames.length - 1),
      autoplay: false,
    );
    if (wasAutoplay) {
      fireAndForget(
        _persistPrefs(includeOverlays: true),
        'RadarOverlayNotifier.persist',
      );
    }
  }

  void setColorSchemeId(int id) {
    state = state.copyWith(colorSchemeId: id);
    fireAndForget(
      _persistPrefs(includeOverlays: false),
      'RadarOverlayNotifier.persist',
    );
  }

  void setSmooth(bool value) {
    state = state.copyWith(smooth: value);
    fireAndForget(
      _persistPrefs(includeOverlays: false),
      'RadarOverlayNotifier.persist',
    );
  }

  void setSnow(bool value) {
    state = state.copyWith(snow: value);
    fireAndForget(
      _persistPrefs(includeOverlays: false),
      'RadarOverlayNotifier.persist',
    );
  }

  void setShowArrows(bool value) {
    state = state.copyWith(showArrows: value);
    fireAndForget(
      _persistPrefs(includeOverlays: true),
      'RadarOverlayNotifier.persist',
    );
  }

  void setShowCells(bool value) {
    state = state.copyWith(showCells: value, clearStormCells: !value);
    fireAndForget(
      _persistPrefs(includeOverlays: true),
      'RadarOverlayNotifier.persist',
    );
    if (value) {
      _scheduleViewportFetches();
    }
    _syncLiveUpdates();
  }

  void setShowLightning(bool value) {
    state = state.copyWith(showLightning: value, clearLightning: !value);
    fireAndForget(
      _persistPrefs(includeOverlays: true),
      'RadarOverlayNotifier.persist',
    );
    if (value) {
      _scheduleViewportFetches();
    }
    _syncLiveUpdates();
  }

  void setShowAlerts(bool value) {
    if (!value) {
      _alertsGate.cancel('alerts disabled');
    }
    state = state.copyWith(
      showAlerts: value,
      clearAlerts: !value,
      alertsLoading: false,
    );
    fireAndForget(
      _persistPrefs(includeOverlays: true),
      'RadarOverlayNotifier.persist',
    );
    if (value && _lastViewportBbox != null) {
      fireAndForget(
        refreshAlerts(bbox: _lastViewportBbox!),
        'RadarOverlayNotifier.refreshAlerts',
      );
    }
    _syncLiveUpdates();
  }

  Future<void> setShowSatellite(bool value) async {
    var satelliteIndex = state.selectedSatelliteIndex;
    if (value && state.satelliteFrames.isNotEmpty) {
      satelliteIndex = state.satelliteFrames.length - 1;
    }
    state = state.copyWith(
      showSatellite: value,
      selectedSatelliteIndex: satelliteIndex,
    );
    await _persistPrefs(includeOverlays: true);
    if (value) {
      if (state.host.isEmpty) await refresh(force: true);
    }
    _syncLiveUpdates();
  }

  void setShowCoverage(bool value) {
    state = state.copyWith(showCoverage: value);
    fireAndForget(
      _persistPrefs(includeOverlays: true),
      'RadarOverlayNotifier.persist',
    );
  }

  void setAutoplay(bool playing) {
    if (!playing) {
      _stopAutoplay();
      state = state.copyWith(autoplay: false);
      fireAndForget(
        _persistPrefs(includeOverlays: true),
        'RadarOverlayNotifier.persist',
      );
      return;
    }
    final length = state.usesSatelliteTimeline
        ? state.satelliteFrames.length
        : state.frames.length;
    if (length < 2) return;
    if (_paused) {
      state = state.copyWith(autoplay: true);
      return;
    }
    state = state.copyWith(autoplay: true);
    fireAndForget(
      _persistPrefs(includeOverlays: true),
      'RadarOverlayNotifier.persist',
    );
    _autoplayTimer?.cancel();
    _autoplayTimer = Timer.periodic(AppConstants.libreWxrAutoplayInterval, (_) {
      if (!state.autoplay) return;
      if (state.usesSatelliteTimeline) {
        if (state.satelliteFrames.isEmpty) return;
        final next =
            (state.selectedSatelliteIndex + 1) % state.satelliteFrames.length;
        state = state.copyWith(selectedSatelliteIndex: next);
        return;
      }
      if (state.frames.isEmpty) return;
      final next = (state.selectedIndex + 1) % state.frames.length;
      state = state.copyWith(selectedIndex: next);
    });
  }

  void toggleAutoplay() => setAutoplay(!state.autoplay);

  Future<void> refresh({bool force = false}) async {
    if (!state.enabled && !force && !state.showSatellite) return;
    if (state.loading) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final maps = await _radar.fetchMaps();
      if (!ref.mounted) return;
      if (!state.enabled && !state.showSatellite) {
        state = state.copyWith(loading: false);
        return;
      }
      _applyWeatherMaps(maps);
    } catch (e, st) {
      debugLogError('RadarOverlayNotifier.refresh', e, st);
      if (!ref.mounted) return;
      if (!state.enabled && !state.showSatellite) {
        state = state.copyWith(loading: false);
        return;
      }
      state = state.copyWith(loading: false, errorKey: 'error_occurred');
    }
  }

  void _applyWeatherMaps(LibreWxrWeatherMaps maps) {
    final timeline = maps.timeline;
    final satellite = maps.satelliteInfrared;
    var colorId = state.colorSchemeId;
    if (maps.colorSchemes.isNotEmpty &&
        !maps.colorSchemes.any((s) => s.id == colorId)) {
      colorId = maps.colorSchemes.first.id;
    }
    if (timeline.isEmpty && satellite.isEmpty) {
      state = state.copyWith(
        loading: false,
        host: maps.host,
        frames: const [],
        satelliteFrames: const [],
        colorSchemes: maps.colorSchemes,
        colorSchemeId: colorId,
        errorKey: 'error_occurred',
      );
      return;
    }
    final previousPath = state.selectedFrame?.path;
    var selected = maps.defaultFrameIndex;
    if (previousPath != null) {
      final kept = timeline.indexWhere((f) => f.path == previousPath);
      if (kept >= 0) selected = kept;
    }
    var satIndex = satellite.isEmpty ? 0 : satellite.length - 1;
    final previousSat = state.selectedSatelliteFrame?.path;
    if (previousSat != null) {
      final kept = satellite.indexWhere((f) => f.path == previousSat);
      if (kept >= 0) satIndex = kept;
    }
    state = state.copyWith(
      loading: false,
      host: maps.host,
      frames: timeline,
      selectedIndex: selected.clamp(
        0,
        timeline.isEmpty ? 0 : timeline.length - 1,
      ),
      satelliteFrames: satellite,
      selectedSatelliteIndex: satIndex,
      colorSchemes: maps.colorSchemes,
      colorSchemeId: colorId,
      clearError: true,
    );
    _scheduleViewportFetches();
  }

  void scheduleViewportRefresh({
    required double west,
    required double south,
    required double east,
    required double north,
  }) {
    _lastViewportBbox = (west: west, south: south, east: east, north: north);
    if (!state.needsBboxLayers) return;
    _viewportDebounce?.cancel();
    _viewportDebounce = Timer(AppConstants.libreWxrAlertsDebounce, () {
      _scheduleViewportFetches();
    });
  }

  void _scheduleViewportFetches() {
    final bbox = _lastViewportBbox;
    if (bbox == null) return;
    if (state.showAlerts) {
      fireAndForget(refreshAlerts(bbox: bbox), 'RadarOverlayNotifier.alerts');
    }
    if (state.showLightning) {
      fireAndForget(
        refreshLightning(bbox: bbox),
        'RadarOverlayNotifier.lightning',
      );
    }
    if (state.showCells) {
      fireAndForget(
        refreshStormCells(bbox: bbox),
        'RadarOverlayNotifier.cells',
      );
    }
  }

  Future<T?> _runBboxFetch<T>({
    required bool enabled,
    required _BboxRequestGate gate,
    required Future<T> Function(RadarCancelToken token) fetch,
    required String logTag,
  }) async {
    if (!enabled) return null;
    final (token, requestId) = gate.begin();
    try {
      final result = await fetch(token);
      if (!gate.isCurrent(requestId)) return null;
      return result;
    } catch (e, st) {
      if (!gate.isCurrent(requestId)) return null;
      if (e is RadarRequestCancelled) return null;
      debugLogError(logTag, e, st);
      if (ref.mounted) {
        state = state.copyWith(errorKey: 'error_occurred');
      }
      return null;
    }
  }

  Future<void> refreshAlerts({required RadarBbox bbox}) async {
    if (!state.showAlerts) return;
    final (token, requestId) = _alertsGate.begin();
    state = state.copyWith(alertsLoading: true);
    try {
      final alerts = await _radar.fetchAlerts(bbox, cancel: token);
      if (!_alertsGate.isCurrent(requestId) || !state.showAlerts) return;
      state = state.copyWith(alerts: alerts, alertsLoading: false);
    } catch (e, st) {
      if (!_alertsGate.isCurrent(requestId)) return;
      if (e is RadarRequestCancelled) return;
      debugLogError('RadarOverlayNotifier.refreshAlerts', e, st);
      if (state.showAlerts) {
        state = state.copyWith(
          alertsLoading: false,
          errorKey: 'error_occurred',
        );
      }
    }
  }

  Future<void> refreshLightning({required RadarBbox bbox}) async {
    final strikes = await _runBboxFetch<List<LibreWxrLightningStrike>>(
      enabled: state.showLightning,
      gate: _lightningGate,
      logTag: 'RadarOverlayNotifier.refreshLightning',
      fetch: (token) => _radar.fetchLightning(bbox, cancel: token),
    );
    if (strikes == null || !state.showLightning) return;
    state = state.copyWith(lightning: strikes);
  }

  Future<void> refreshStormCells({required RadarBbox bbox}) async {
    final cells = await _runBboxFetch<List<LibreWxrStormCell>>(
      enabled: state.showCells,
      gate: _cellsGate,
      logTag: 'RadarOverlayNotifier.refreshStormCells',
      fetch: (token) => _radar.fetchStormCells(bbox, cancel: token),
    );
    if (cells == null || !state.showCells) return;
    state = state.copyWith(stormCells: cells);
  }

  void _ensureLiveUpdates() {
    final needsCatalog = state.needsCatalog;
    final needsBbox = state.needsBboxLayers;
    if (!needsCatalog && !needsBbox) {
      _stopLiveUpdates();
      return;
    }
    _live ??= RadarLiveUpdates(_radar);
    _live!.start(
      catalog: needsCatalog,
      onMaps: (maps) {
        if (!ref.mounted) return;
        _applyWeatherMaps(maps);
      },
      onPoll: () {
        if (state.needsCatalog) {
          fireAndForget(refresh(), 'RadarOverlayNotifier.refresh');
        }
        _scheduleViewportFetches();
      },
    );
  }

  void _stopLiveUpdates() {
    _live?.stop();
  }

  void _stopAutoplay() {
    _autoplayTimer?.cancel();
    _autoplayTimer = null;
  }
}

final radarOverlayProvider =
    NotifierProvider<RadarOverlayNotifier, RadarOverlayState>(
      RadarOverlayNotifier.new,
    );
