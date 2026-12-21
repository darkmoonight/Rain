import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/features/map/application/radar_overlay_state.dart';

/// Persists radar style and overlay toggles without touching live network state.
class RadarPrefsPersister {
  RadarPrefsPersister(this._ref);

  final Ref _ref;

  Future<void> persist(
    RadarOverlayState current, {
    required bool includeOverlays,
  }) async {
    if (!_ref.mounted) return;
    try {
      await _ref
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
              radarAutoplay: includeOverlays
                  ? current.autoplay
                  : s.radarAutoplay,
            ),
          );
    } catch (e, st) {
      debugLogError('RadarPrefsPersister.persist', e, st);
    }
  }
}
