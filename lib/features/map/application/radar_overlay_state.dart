import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/models/librewxr_weather_maps.dart';

/// Session state for the LibreWXR map overlay stack.
class RadarOverlayState {
  const RadarOverlayState({
    this.enabled = false,
    this.loading = false,
    this.host = '',
    this.frames = const [],
    this.selectedIndex = 0,
    this.colorSchemes = const [],
    this.colorSchemeId = AppConstants.libreWxrRadarColorSchemeId,
    this.smooth = true,
    this.snow = true,
    this.showArrows = false,
    this.showCells = false,
    this.showLightning = false,
    this.showAlerts = false,
    this.showSatellite = false,
    this.showCoverage = false,
    this.satelliteFrames = const [],
    this.selectedSatelliteIndex = 0,
    this.alerts = const [],
    this.alertsLoading = false,
    this.lightning = const [],
    this.stormCells = const [],
    this.autoplay = false,
    this.errorKey,
  });

  final bool enabled;
  final bool loading;
  final String host;
  final List<LibreWxrRadarFrame> frames;
  final int selectedIndex;
  final List<LibreWxrColorScheme> colorSchemes;
  final int colorSchemeId;
  final bool smooth;
  final bool snow;
  final bool showArrows;
  final bool showCells;
  final bool showLightning;
  final bool showAlerts;
  final bool showSatellite;
  final bool showCoverage;
  final List<LibreWxrRadarFrame> satelliteFrames;
  final int selectedSatelliteIndex;
  final List<LibreWxrAlertFeature> alerts;
  final bool alertsLoading;
  final List<LibreWxrLightningStrike> lightning;
  final List<LibreWxrStormCell> stormCells;
  final bool autoplay;
  final String? errorKey;

  LibreWxrRadarFrame? get selectedFrame {
    if (frames.isEmpty) return null;
    final index = selectedIndex.clamp(0, frames.length - 1);
    return frames[index];
  }

  LibreWxrRadarFrame? get selectedSatelliteFrame {
    if (satelliteFrames.isEmpty) return null;
    final index = selectedSatelliteIndex.clamp(0, satelliteFrames.length - 1);
    return satelliteFrames[index];
  }

  /// True when scrubbing satellite frames instead of radar.
  bool get usesSatelliteTimeline =>
      !enabled && showSatellite && satelliteFrames.isNotEmpty;

  /// True when no LibreWXR layer is active this session.
  bool get stackIdle =>
      !enabled &&
      !showArrows &&
      !showCells &&
      !showLightning &&
      !showAlerts &&
      !showSatellite &&
      !showCoverage;

  /// Whether the frame scrubber (and layers affordance) should show.
  bool get showScrubber =>
      (enabled && frames.isNotEmpty) ||
      showSatellite ||
      showAlerts ||
      showLightning ||
      showCells ||
      showCoverage;

  bool get needsCatalog => enabled || showSatellite;

  bool get needsBboxLayers => showAlerts || showLightning || showCells;

  bool get needsLiveUpdates => needsCatalog || needsBboxLayers;

  RadarOverlayState copyWith({
    bool? enabled,
    bool? loading,
    String? host,
    List<LibreWxrRadarFrame>? frames,
    int? selectedIndex,
    List<LibreWxrColorScheme>? colorSchemes,
    int? colorSchemeId,
    bool? smooth,
    bool? snow,
    bool? showArrows,
    bool? showCells,
    bool? showLightning,
    bool? showAlerts,
    bool? showSatellite,
    bool? showCoverage,
    List<LibreWxrRadarFrame>? satelliteFrames,
    int? selectedSatelliteIndex,
    List<LibreWxrAlertFeature>? alerts,
    bool? alertsLoading,
    List<LibreWxrLightningStrike>? lightning,
    List<LibreWxrStormCell>? stormCells,
    bool? autoplay,
    String? errorKey,
    bool clearError = false,
    bool clearAlerts = false,
    bool clearLightning = false,
    bool clearStormCells = false,
  }) => RadarOverlayState(
    enabled: enabled ?? this.enabled,
    loading: loading ?? this.loading,
    host: host ?? this.host,
    frames: frames ?? this.frames,
    selectedIndex: selectedIndex ?? this.selectedIndex,
    colorSchemes: colorSchemes ?? this.colorSchemes,
    colorSchemeId: colorSchemeId ?? this.colorSchemeId,
    smooth: smooth ?? this.smooth,
    snow: snow ?? this.snow,
    showArrows: showArrows ?? this.showArrows,
    showCells: showCells ?? this.showCells,
    showLightning: showLightning ?? this.showLightning,
    showAlerts: showAlerts ?? this.showAlerts,
    showSatellite: showSatellite ?? this.showSatellite,
    showCoverage: showCoverage ?? this.showCoverage,
    satelliteFrames: satelliteFrames ?? this.satelliteFrames,
    selectedSatelliteIndex:
        selectedSatelliteIndex ?? this.selectedSatelliteIndex,
    alerts: clearAlerts ? const [] : (alerts ?? this.alerts),
    alertsLoading: alertsLoading ?? this.alertsLoading,
    lightning: clearLightning ? const [] : (lightning ?? this.lightning),
    stormCells: clearStormCells ? const [] : (stormCells ?? this.stormCells),
    autoplay: autoplay ?? this.autoplay,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );
}
