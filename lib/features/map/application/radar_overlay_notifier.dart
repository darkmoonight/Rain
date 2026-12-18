import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/data/datasources/librewxr_alerts_bbox.dart';
import 'package:rain/data/datasources/librewxr_remote_datasource.dart';
import 'package:rain/data/datasources/librewxr_ws_client.dart';
import 'package:rain/data/models/librewxr_weather_maps.dart';
import 'package:rain/features/map/application/radar_overlay_state.dart';

/// Tracks in-flight bbox GeoJSON requests so newer calls supersede older ones.
class _BboxRequestGate {
  CancelToken? token;
  int requestId = 0;

  (CancelToken, int) begin() {
    token?.cancel('superseded');
    final next = CancelToken();
    token = next;
    return (next, ++requestId);
  }

  void cancel(String reason) {
    token?.cancel(reason);
    token = null;
  }

  bool isCurrent(int id) => id == requestId;
}

/// LibreWXR map overlay: catalog, timeline, layers, and live refresh.
class RadarOverlayNotifier extends Notifier<RadarOverlayState> {
  Timer? _refreshTimer;
  Timer? _autoplayTimer;
  Timer? _viewportDebounce;
  LibreWxrAlertsBbox? _lastViewportBbox;
  final _alertsGate = _BboxRequestGate();
  final _lightningGate = _BboxRequestGate();
  final _cellsGate = _BboxRequestGate();
  LibreWxrWsClient? _ws;
  bool _wsConnected = false;

  @override
  RadarOverlayState build() {
    ref.onDispose(() {
      _refreshTimer?.cancel();
      _autoplayTimer?.cancel();
      _viewportDebounce?.cancel();
      _cancelBboxRequests('disposed');
      _ws?.dispose();
      _ws = null;
    });

    // Cold start keeps the stack off; style prefs apply immediately.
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

  LibreWxrRemoteDatasource get _remote =>
      ref.read(libreWxrRemoteDatasourceProvider);

  void _cancelBboxRequests(String reason) {
    _alertsGate.cancel(reason);
    _lightningGate.cancel(reason);
    _cellsGate.cancel(reason);
  }

  Future<void> _persistPrefs({required bool includeOverlays}) async {
    if (!ref.mounted) return;
    final current = state;
    await ref
        .read(settingsProvider.notifier)
        .apply(
          (s) => s.copyWith(
            radarEnabled: false,
            radarColorSchemeId: current.colorSchemeId,
            radarSmooth: current.smooth,
            radarSnow: current.snow,
            radarArrows: includeOverlays ? current.showArrows : s.radarArrows,
            radarCells: includeOverlays ? current.showCells : s.radarCells,
            radarLightning: includeOverlays
                ? current.showLightning
                : s.radarLightning,
            radarAlerts: includeOverlays ? current.showAlerts : s.radarAlerts,
            radarSatellite: includeOverlays
                ? current.showSatellite
                : s.radarSatellite,
            radarCoverage: includeOverlays
                ? current.showCoverage
                : s.radarCoverage,
            radarAutoplay: includeOverlays ? current.autoplay : s.radarAutoplay,
          ),
        );
  }

  void _syncLiveUpdates() {
    if (state.needsLiveUpdates) {
      _ensureLiveUpdates();
    } else {
      _stopLiveUpdates();
    }
  }

  /// Enables radar tiles (and restores saved overlays when starting from idle).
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
    _ensureLiveUpdates();
    if (wasIdle && prefs.radarAutoplay) {
      setAutoplay(true);
    }
  }

  /// Clears the whole stack after persisting overlay prefs.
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

  /// Map FAB: shutdown when active, otherwise enable radar + saved overlays.
  Future<void> toggle() {
    if (!state.stackIdle) return shutdownStack();
    return setEnabled(true);
  }

  void selectFrame(int index) {
    if (state.usesSatelliteTimeline) {
      if (state.satelliteFrames.isEmpty) return;
      _stopAutoplay();
      state = state.copyWith(
        selectedSatelliteIndex: index.clamp(
          0,
          state.satelliteFrames.length - 1,
        ),
        autoplay: false,
      );
      unawaited(_persistPrefs(includeOverlays: true));
      return;
    }
    if (state.frames.isEmpty) return;
    _stopAutoplay();
    state = state.copyWith(
      selectedIndex: index.clamp(0, state.frames.length - 1),
      autoplay: false,
    );
    unawaited(_persistPrefs(includeOverlays: true));
  }

  void setColorSchemeId(int id) {
    state = state.copyWith(colorSchemeId: id);
    unawaited(_persistPrefs(includeOverlays: false));
  }

  void setSmooth(bool value) {
    state = state.copyWith(smooth: value);
    unawaited(_persistPrefs(includeOverlays: false));
  }

  void setSnow(bool value) {
    state = state.copyWith(snow: value);
    unawaited(_persistPrefs(includeOverlays: false));
  }

  void setShowArrows(bool value) {
    state = state.copyWith(showArrows: value);
    unawaited(_persistPrefs(includeOverlays: true));
  }

  void setShowCells(bool value) {
    state = state.copyWith(showCells: value, clearStormCells: !value);
    unawaited(_persistPrefs(includeOverlays: true));
    if (value) {
      _scheduleViewportFetches();
    }
    _syncLiveUpdates();
  }

  void setShowLightning(bool value) {
    state = state.copyWith(showLightning: value, clearLightning: !value);
    unawaited(_persistPrefs(includeOverlays: true));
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
    unawaited(_persistPrefs(includeOverlays: true));
    if (value && _lastViewportBbox != null) {
      unawaited(refreshAlerts(bbox: _lastViewportBbox!));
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
    unawaited(_persistPrefs(includeOverlays: true));
  }

  void setAutoplay(bool playing) {
    if (!playing) {
      _stopAutoplay();
      state = state.copyWith(autoplay: false);
      unawaited(_persistPrefs(includeOverlays: true));
      return;
    }
    final length = state.usesSatelliteTimeline
        ? state.satelliteFrames.length
        : state.frames.length;
    if (length < 2) return;
    state = state.copyWith(autoplay: true);
    unawaited(_persistPrefs(includeOverlays: true));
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
      final maps = await _remote.fetchWeatherMaps();
      _applyWeatherMaps(maps);
    } catch (e, st) {
      debugLogError('RadarOverlayNotifier.refresh', e, st);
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

  /// Debounced viewport reload for alerts, lightning, and storm cells.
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
    if (state.showAlerts) unawaited(refreshAlerts(bbox: bbox));
    if (state.showLightning) unawaited(refreshLightning(bbox: bbox));
    if (state.showCells) unawaited(refreshStormCells(bbox: bbox));
  }

  Future<T?> _runBboxFetch<T>({
    required bool enabled,
    required _BboxRequestGate gate,
    required Future<T> Function(CancelToken token) fetch,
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
      if (e is DioException && CancelToken.isCancel(e)) return null;
      debugLogError(logTag, e, st);
      return null;
    }
  }

  Future<void> refreshAlerts({required LibreWxrAlertsBbox bbox}) async {
    if (!state.showAlerts) return;
    final (token, requestId) = _alertsGate.begin();
    state = state.copyWith(alertsLoading: true);
    try {
      final alerts = await _remote.fetchAlerts(
        west: bbox.west,
        south: bbox.south,
        east: bbox.east,
        north: bbox.north,
        cancelToken: token,
      );
      if (!_alertsGate.isCurrent(requestId) || !state.showAlerts) return;
      state = state.copyWith(alerts: alerts, alertsLoading: false);
    } catch (e, st) {
      if (!_alertsGate.isCurrent(requestId)) return;
      if (e is DioException && CancelToken.isCancel(e)) return;
      debugLogError('RadarOverlayNotifier.refreshAlerts', e, st);
      if (state.showAlerts) {
        state = state.copyWith(alertsLoading: false);
      }
    }
  }

  Future<void> refreshLightning({required LibreWxrAlertsBbox bbox}) async {
    final strikes = await _runBboxFetch<List<LibreWxrLightningStrike>>(
      enabled: state.showLightning,
      gate: _lightningGate,
      logTag: 'RadarOverlayNotifier.refreshLightning',
      fetch: (token) => _remote.fetchLightning(
        west: bbox.west,
        south: bbox.south,
        east: bbox.east,
        north: bbox.north,
        cancelToken: token,
      ),
    );
    if (strikes == null || !state.showLightning) return;
    state = state.copyWith(lightning: strikes);
  }

  Future<void> refreshStormCells({required LibreWxrAlertsBbox bbox}) async {
    final cells = await _runBboxFetch<List<LibreWxrStormCell>>(
      enabled: state.showCells,
      gate: _cellsGate,
      logTag: 'RadarOverlayNotifier.refreshStormCells',
      fetch: (token) => _remote.fetchStormCells(
        west: bbox.west,
        south: bbox.south,
        east: bbox.east,
        north: bbox.north,
        cancelToken: token,
      ),
    );
    if (cells == null || !state.showCells) return;
    state = state.copyWith(stormCells: cells);
  }

  void _ensureLiveUpdates() {
    final needsCatalog = state.needsCatalog;
    final needsBbox = state.needsBboxLayers;

    if (needsCatalog) {
      _ws ??= LibreWxrWsClient(
        onPayload: _onWsPayload,
        onConnectionChanged: (connected) {
          if (!ref.mounted) return;
          _wsConnected = connected;
          if (!state.needsLiveUpdates) {
            _refreshTimer?.cancel();
            _refreshTimer = null;
            return;
          }
          _scheduleRefresh(catalog: state.needsCatalog && !connected);
        },
      );
      _ws!.start();
    } else {
      _ws?.stop();
      _wsConnected = false;
    }

    if (!needsCatalog && !needsBbox) {
      _refreshTimer?.cancel();
      _refreshTimer = null;
      return;
    }
    _scheduleRefresh(catalog: needsCatalog && !_wsConnected);
  }

  void _stopLiveUpdates() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _ws?.stop();
    _wsConnected = false;
  }

  void _onWsPayload(String topic, Map<String, dynamic> data) {
    if (!ref.mounted) return;
    if (topic != 'weather-maps') return;
    try {
      final maps = _remote.applyWeatherMapsJson(data);
      _applyWeatherMaps(maps);
    } catch (e, st) {
      debugLogError('RadarOverlayNotifier._onWsPayload', e, st);
    }
  }

  void _scheduleRefresh({required bool catalog}) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(AppConstants.libreWxrRadarRefreshInterval, (
      _,
    ) {
      if (catalog && state.needsCatalog) {
        unawaited(refresh());
      }
      _scheduleViewportFetches();
    });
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
