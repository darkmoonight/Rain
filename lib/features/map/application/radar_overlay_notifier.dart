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

/// Controls LibreWXR radar overlay enablement, timeline, layers, and refresh.
class RadarOverlayNotifier extends Notifier<RadarOverlayState> {
  Timer? _refreshTimer;
  Timer? _autoplayTimer;
  Timer? _viewportDebounce;
  LibreWxrAlertsBbox? _lastViewportBbox;
  CancelToken? _alertsCancelToken;
  CancelToken? _lightningCancelToken;
  CancelToken? _cellsCancelToken;
  int _alertsRequestId = 0;
  int _lightningRequestId = 0;
  int _cellsRequestId = 0;
  LibreWxrWsClient? _ws;
  bool _wsConnected = false;

  @override
  RadarOverlayState build() {
    ref.onDispose(() {
      _refreshTimer?.cancel();
      _autoplayTimer?.cancel();
      _viewportDebounce?.cancel();
      _alertsCancelToken?.cancel('disposed');
      _lightningCancelToken?.cancel('disposed');
      _cellsCancelToken?.cancel('disposed');
      _ws?.dispose();
      _ws = null;
    });

    // Cold start: never auto-enable the stack. Style prefs restore immediately;
    // overlay prefs apply when the user turns radar on (see [setEnabled]).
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
      clearError: true,
    );
    await _persistPrefs(includeOverlays: true);
    await refresh(force: true);
    _ensureLiveUpdates();
    if (wasIdle && prefs.radarAutoplay) {
      setAutoplay(true);
    }
  }

  Future<void> toggle() => setEnabled(!state.enabled);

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
      _alertsCancelToken?.cancel('alerts disabled');
      _alertsCancelToken = null;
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

  /// Debounced reload of alerts / lightning / storm-cells for the viewport.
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

  Future<void> refreshAlerts({required LibreWxrAlertsBbox bbox}) async {
    if (!state.showAlerts) return;
    _alertsCancelToken?.cancel('superseded');
    final cancelToken = CancelToken();
    _alertsCancelToken = cancelToken;
    final requestId = ++_alertsRequestId;
    state = state.copyWith(alertsLoading: true);
    try {
      final alerts = await _remote.fetchAlerts(
        west: bbox.west,
        south: bbox.south,
        east: bbox.east,
        north: bbox.north,
        cancelToken: cancelToken,
      );
      if (requestId != _alertsRequestId || !state.showAlerts) return;
      state = state.copyWith(alerts: alerts, alertsLoading: false);
    } catch (e, st) {
      if (requestId != _alertsRequestId) return;
      if (e is DioException && CancelToken.isCancel(e)) return;
      debugLogError('RadarOverlayNotifier.refreshAlerts', e, st);
      if (state.showAlerts) {
        state = state.copyWith(alertsLoading: false);
      }
    }
  }

  Future<void> refreshLightning({required LibreWxrAlertsBbox bbox}) async {
    if (!state.showLightning) return;
    _lightningCancelToken?.cancel('superseded');
    final cancelToken = CancelToken();
    _lightningCancelToken = cancelToken;
    final requestId = ++_lightningRequestId;
    try {
      final strikes = await _remote.fetchLightning(
        west: bbox.west,
        south: bbox.south,
        east: bbox.east,
        north: bbox.north,
        cancelToken: cancelToken,
      );
      if (requestId != _lightningRequestId || !state.showLightning) return;
      state = state.copyWith(lightning: strikes);
    } catch (e, st) {
      if (requestId != _lightningRequestId) return;
      if (e is DioException && CancelToken.isCancel(e)) return;
      debugLogError('RadarOverlayNotifier.refreshLightning', e, st);
    }
  }

  Future<void> refreshStormCells({required LibreWxrAlertsBbox bbox}) async {
    if (!state.showCells) return;
    _cellsCancelToken?.cancel('superseded');
    final cancelToken = CancelToken();
    _cellsCancelToken = cancelToken;
    final requestId = ++_cellsRequestId;
    try {
      final cells = await _remote.fetchStormCells(
        west: bbox.west,
        south: bbox.south,
        east: bbox.east,
        north: bbox.north,
        cancelToken: cancelToken,
      );
      if (requestId != _cellsRequestId || !state.showCells) return;
      state = state.copyWith(stormCells: cells);
    } catch (e, st) {
      if (requestId != _cellsRequestId) return;
      if (e is DioException && CancelToken.isCancel(e)) return;
      debugLogError('RadarOverlayNotifier.refreshStormCells', e, st);
    }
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
