import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/data/datasources/librewxr_remote_datasource.dart';
import 'package:rain/data/datasources/librewxr_ws_client.dart';
import 'package:rain/data/models/librewxr_weather_maps.dart';
import 'package:rain/features/map/application/radar_overlay_state.dart';

/// Controls LibreWXR radar overlay enablement, timeline, layers, and refresh.
class RadarOverlayNotifier extends Notifier<RadarOverlayState> {
  Timer? _refreshTimer;
  Timer? _autoplayTimer;
  Timer? _alertsDebounce;
  ({double west, double south, double east, double north})? _lastAlertsBbox;
  CancelToken? _alertsCancelToken;
  CancelToken? _lightningCancelToken;
  CancelToken? _cellsCancelToken;
  int _alertsRequestId = 0;
  int _lightningRequestId = 0;
  int _cellsRequestId = 0;
  LibreWxrWsClient? _ws;
  bool _restoring = false;

  @override
  RadarOverlayState build() {
    ref.onDispose(() {
      _refreshTimer?.cancel();
      _autoplayTimer?.cancel();
      _alertsDebounce?.cancel();
      _alertsCancelToken?.cancel('disposed');
      _lightningCancelToken?.cancel('disposed');
      _cellsCancelToken?.cancel('disposed');
      _ws?.dispose();
      _ws = null;
    });

    final settings = ref.read(settingsProvider);
    final colorId = settings.radarColorSchemeId <= 0
        ? AppConstants.libreWxrRadarColorSchemeId
        : settings.radarColorSchemeId;
    final initial = RadarOverlayState(
      enabled: settings.radarEnabled,
      colorSchemeId: colorId,
      smooth: settings.radarSmooth,
      snow: settings.radarSnow,
      showArrows: settings.radarArrows,
      showCells: settings.radarCells,
      showLightning: settings.radarLightning,
      showAlerts: settings.radarAlerts,
      showSatellite: settings.radarSatellite,
      autoplay: settings.radarAutoplay,
    );

    Future.microtask(() => _restoreAfterBuild(initial));
    return initial;
  }

  LibreWxrRemoteDatasource get _remote =>
      ref.read(libreWxrRemoteDatasourceProvider);

  Future<void> _restoreAfterBuild(RadarOverlayState initial) async {
    if (!ref.mounted || _restoring) return;
    _restoring = true;
    try {
      final needsCatalog = initial.enabled || initial.showSatellite;
      if (needsCatalog) {
        await refresh(force: true);
        _ensureLiveUpdates();
      }
      if (initial.autoplay) {
        setAutoplay(true);
      }
      if (_lastAlertsBbox != null) {
        _scheduleViewportFetches();
      }
    } finally {
      _restoring = false;
    }
  }

  Future<void> _persistPrefs() async {
    if (!ref.mounted) return;
    final current = state;
    await ref.read(settingsProvider.notifier).apply(
      (s) => s.copyWith(
        radarEnabled: current.enabled,
        radarColorSchemeId: current.colorSchemeId,
        radarSmooth: current.smooth,
        radarSnow: current.snow,
        radarArrows: current.showArrows,
        radarCells: current.showCells,
        radarLightning: current.showLightning,
        radarAlerts: current.showAlerts,
        radarSatellite: current.showSatellite,
        radarAutoplay: current.autoplay,
      ),
    );
  }

  /// Toggles radar tiles; loads metadata when turning on.
  Future<void> setEnabled(bool enabled) async {
    if (!enabled) {
      _stopAutoplay();
      state = state.copyWith(
        enabled: false,
        autoplay: false,
        clearError: true,
      );
      await _persistPrefs();
      if (!state.showSatellite && !state.showAlerts) {
        _stopLiveUpdates();
      } else {
        _ensureLiveUpdates();
      }
      return;
    }
    state = state.copyWith(enabled: true, clearError: true);
    await _persistPrefs();
    await refresh(force: true);
    _ensureLiveUpdates();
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
      unawaited(_persistPrefs());
      return;
    }
    if (state.frames.isEmpty) return;
    _stopAutoplay();
    state = state.copyWith(
      selectedIndex: index.clamp(0, state.frames.length - 1),
      autoplay: false,
    );
    unawaited(_persistPrefs());
  }

  void setColorSchemeId(int id) {
    state = state.copyWith(colorSchemeId: id);
    unawaited(_persistPrefs());
  }

  void setSmooth(bool value) {
    state = state.copyWith(smooth: value);
    unawaited(_persistPrefs());
  }

  void setSnow(bool value) {
    state = state.copyWith(snow: value);
    unawaited(_persistPrefs());
  }

  void setShowArrows(bool value) {
    state = state.copyWith(showArrows: value);
    unawaited(_persistPrefs());
  }

  void setShowCells(bool value) {
    state = state.copyWith(
      showCells: value,
      clearStormCells: !value,
    );
    unawaited(_persistPrefs());
    if (value) {
      _scheduleViewportFetches();
      _ensureLiveUpdates();
    }
  }

  void setShowLightning(bool value) {
    state = state.copyWith(
      showLightning: value,
      clearLightning: !value,
    );
    unawaited(_persistPrefs());
    if (value) {
      _scheduleViewportFetches();
      _ensureLiveUpdates();
    }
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
    unawaited(_persistPrefs());
    if (value) {
      _ensureLiveUpdates();
      if (_lastAlertsBbox != null) {
        unawaited(refreshAlerts(bbox: _lastAlertsBbox!));
      }
    } else if (!state.enabled && !state.showSatellite) {
      _stopLiveUpdates();
    }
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
    await _persistPrefs();
    if (value) {
      if (state.host.isEmpty) await refresh(force: true);
      _ensureLiveUpdates();
    } else if (!state.enabled && !state.showAlerts) {
      _stopLiveUpdates();
    }
  }

  void setAutoplay(bool playing) {
    if (!playing) {
      _stopAutoplay();
      state = state.copyWith(autoplay: false);
      unawaited(_persistPrefs());
      return;
    }
    final length = state.usesSatelliteTimeline
        ? state.satelliteFrames.length
        : state.frames.length;
    if (length < 2) return;
    state = state.copyWith(autoplay: true);
    unawaited(_persistPrefs());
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

  /// Reloads weather-maps metadata from LibreWXR (HTTP; used as WS fallback).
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
    if (state.showAlerts && _lastAlertsBbox != null) {
      unawaited(refreshAlerts(bbox: _lastAlertsBbox!));
    }
    _scheduleViewportFetches();
  }

  /// Debounced alert / lightning / storm-cell reload for the current viewport.
  void scheduleAlertsRefresh({
    required double west,
    required double south,
    required double east,
    required double north,
  }) {
    _lastAlertsBbox = (west: west, south: south, east: east, north: north);
    if (!state.showAlerts && !state.showLightning && !state.showCells) {
      return;
    }
    _alertsDebounce?.cancel();
    _alertsDebounce = Timer(AppConstants.libreWxrAlertsDebounce, () {
      _scheduleViewportFetches();
    });
  }

  void _scheduleViewportFetches() {
    final bbox = _lastAlertsBbox;
    if (bbox == null) return;
    if (state.showAlerts) unawaited(refreshAlerts(bbox: bbox));
    if (state.showLightning) unawaited(refreshLightning(bbox: bbox));
    if (state.showCells) unawaited(refreshStormCells(bbox: bbox));
  }

  Future<void> refreshAlerts({
    required ({double west, double south, double east, double north}) bbox,
  }) async {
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
      // Keep last successful alerts in memory on transient failure.
      if (state.showAlerts) {
        state = state.copyWith(alertsLoading: false);
      }
    }
  }

  Future<void> refreshLightning({
    required ({double west, double south, double east, double north}) bbox,
  }) async {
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

  Future<void> refreshStormCells({
    required ({double west, double south, double east, double north}) bbox,
  }) async {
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
    final needsCatalog = state.enabled || state.showSatellite;
    final needsBbox =
        state.showAlerts || state.showLightning || state.showCells;

    if (needsCatalog) {
      _ws ??= LibreWxrWsClient(
        onPayload: _onWsPayload,
        onConnectionChanged: (connected) {
          if (!ref.mounted) return;
          state = state.copyWith(wsConnected: connected);
          final stillNeedsCatalog = state.enabled || state.showSatellite;
          final stillNeedsBbox =
              state.showAlerts || state.showLightning || state.showCells;
          if (!stillNeedsCatalog && !stillNeedsBbox) {
            _refreshTimer?.cancel();
            _refreshTimer = null;
            return;
          }
          // WS covers weather-maps when connected; HTTP poll is the fallback.
          _scheduleRefresh(catalog: stillNeedsCatalog && !connected);
        },
      );
      _ws!.start();
    } else {
      _ws?.stop();
      if (ref.mounted) {
        state = state.copyWith(wsConnected: false);
      }
    }

    if (!needsCatalog && !needsBbox) {
      _refreshTimer?.cancel();
      _refreshTimer = null;
      return;
    }
    _scheduleRefresh(catalog: needsCatalog && !state.wsConnected);
  }

  void _stopLiveUpdates() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _ws?.stop();
    if (ref.mounted) {
      state = state.copyWith(wsConnected: false);
    }
  }

  void _onWsPayload(
    String topic,
    Map<String, dynamic> data, {
    required bool snapshot,
  }) {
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
    _refreshTimer = Timer.periodic(
      AppConstants.libreWxrRadarRefreshInterval,
      (_) {
        if (catalog && (state.enabled || state.showSatellite)) {
          unawaited(refresh());
        }
        _scheduleViewportFetches();
      },
    );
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
