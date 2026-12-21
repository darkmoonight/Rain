import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/utils/show_snack_bar.dart';
import 'package:rain/features/map/presentation/widgets/radar_frame_scrubber.dart';
import 'package:rain/features/map/presentation/widgets/radar_layers_sheet.dart';
import 'package:rain/core/widgets/map_tiles.dart';
import 'package:rain/domain/entities/radar.dart';
import 'package:rain/features/map/application/radar_overlay_notifier.dart';
import 'package:rain/i18n/tr.dart';

int _radarTileSize(BuildContext context) =>
    AppConstants.libreWxrTileSizeForDpr(MediaQuery.devicePixelRatioOf(context));

CacheStore? _radarStore(WidgetRef ref) =>
    ref.watch(mapTileCachesProvider).asData?.value.radar;

/// Radar tile overlay; rebuilds only when radar frame or style fields change.
class RadarTileLayer extends ConsumerWidget {
  const RadarTileLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radar = ref.watch(
      radarOverlayProvider.select(
        (s) => (
          enabled: s.enabled,
          host: s.host,
          frame: s.selectedFrame,
          colorSchemeId: s.colorSchemeId,
          smooth: s.smooth,
          snow: s.snow,
          showArrows: s.showArrows,
          showCells: s.showCells,
          showLightning: s.showLightning,
        ),
      ),
    );
    final frame = radar.frame;
    if (!radar.enabled || radar.host.isEmpty || frame == null) {
      return const SizedBox.shrink();
    }
    final style = Theme.of(context).brightness == Brightness.dark
        ? 'light'
        : 'dark';
    final repo = ref.read(radarRepositoryProvider);
    return buildLibreWxrRadarTileLayer(
      urlTemplate: repo.radarTileUrl(
        host: radar.host,
        frame: frame,
        colorSchemeId: radar.colorSchemeId,
        tileSize: _radarTileSize(context),
        smooth: radar.smooth,
        snow: radar.snow,
        arrows: radar.showArrows ? style : null,
        cells: radar.showCells ? style : null,
        lightning: radar.showLightning
            ? AppConstants.libreWxrLightningTileStyle
            : null,
      ),
      cacheStore: _radarStore(ref),
    );
  }
}

/// Satellite infrared tiles.
class SatelliteTileLayer extends ConsumerWidget {
  const SatelliteTileLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radar = ref.watch(
      radarOverlayProvider.select(
        (s) => (
          showSatellite: s.showSatellite,
          host: s.host,
          frame: s.selectedSatelliteFrame,
        ),
      ),
    );
    final frame = radar.frame;
    if (!radar.showSatellite || radar.host.isEmpty || frame == null) {
      return const SizedBox.shrink();
    }
    final repo = ref.read(radarRepositoryProvider);
    return buildLibreWxrSatelliteTileLayer(
      urlTemplate: repo.satelliteTileUrl(
        host: radar.host,
        frame: frame,
        tileSize: _radarTileSize(context),
      ),
      cacheStore: _radarStore(ref),
    );
  }
}

/// Coverage mask tiles.
class CoverageTileLayer extends ConsumerWidget {
  const CoverageTileLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radar = ref.watch(
      radarOverlayProvider.select(
        (s) => (showCoverage: s.showCoverage, host: s.host),
      ),
    );
    if (!radar.showCoverage) return const SizedBox.shrink();
    final host = radar.host.isEmpty
        ? AppConstants.libreWxrDefaultTileHost
        : radar.host;
    final repo = ref.read(radarRepositoryProvider);
    return buildLibreWxrCoverageTileLayer(
      urlTemplate: repo.coverageTileUrl(
        host: host,
        tileSize: _radarTileSize(context),
      ),
      cacheStore: _radarStore(ref),
    );
  }
}

/// Alert polygons, memoized by alert-list identity and theme colors.
class AlertsLayer extends ConsumerStatefulWidget {
  const AlertsLayer({super.key, required this.hitNotifier});

  final LayerHitNotifier<LibreWxrAlertFeature> hitNotifier;

  @override
  ConsumerState<AlertsLayer> createState() => _AlertsLayerState();
}

class _AlertsLayerState extends ConsumerState<AlertsLayer> {
  List<LibreWxrAlertFeature>? _alerts;
  Color? _fill;
  Color? _border;
  List<Polygon<LibreWxrAlertFeature>> _polygons = const [];

  @override
  Widget build(BuildContext context) {
    final visible = ref.watch(
      radarOverlayProvider.select((s) => (s.showAlerts, s.alerts)),
    );
    if (!visible.$1 || visible.$2.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final fill = scheme.error.withValues(alpha: 0.22);
    final border = scheme.error.withValues(alpha: 0.85);
    if (!identical(_alerts, visible.$2) || _fill != fill || _border != border) {
      _alerts = visible.$2;
      _fill = fill;
      _border = border;
      _polygons = buildLibreWxrAlertPolygons(
        alerts: visible.$2,
        fill: fill,
        border: border,
      );
    }
    return PolygonLayer<LibreWxrAlertFeature>(
      hitNotifier: widget.hitNotifier,
      polygons: _polygons,
    );
  }
}

/// Lightning strike markers.
class LightningLayer extends ConsumerStatefulWidget {
  const LightningLayer({super.key});

  @override
  ConsumerState<LightningLayer> createState() => _LightningLayerState();
}

class _LightningLayerState extends ConsumerState<LightningLayer> {
  List<LibreWxrLightningStrike>? _strikes;
  Color? _fill;
  Color? _border;
  List<Marker> _markers = const [];

  @override
  Widget build(BuildContext context) {
    final visible = ref.watch(
      radarOverlayProvider.select((s) => (s.showLightning, s.lightning)),
    );
    if (!visible.$1 || visible.$2.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    if (!identical(_strikes, visible.$2) ||
        _fill != scheme.tertiary ||
        _border != scheme.onTertiary) {
      _strikes = visible.$2;
      _fill = scheme.tertiary;
      _border = scheme.onTertiary;
      _markers = [
        for (final strike in visible.$2)
          Marker(
            point: LatLng(strike.lat, strike.lon),
            width: 18,
            height: 18,
            child: GestureDetector(
              onTap: () => _showLightningTip(strike),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.onTertiary),
                ),
              ),
            ),
          ),
      ];
    }
    return MarkerLayer(markers: _markers);
  }
}

/// Storm-cell markers.
class StormCellsLayer extends ConsumerStatefulWidget {
  const StormCellsLayer({super.key});

  @override
  ConsumerState<StormCellsLayer> createState() => _StormCellsLayerState();
}

class _StormCellsLayerState extends ConsumerState<StormCellsLayer> {
  List<LibreWxrStormCell>? _cells;
  Color? _fill;
  Color? _border;
  List<Marker> _markers = const [];

  @override
  Widget build(BuildContext context) {
    final visible = ref.watch(
      radarOverlayProvider.select((s) => (s.showCells, s.stormCells)),
    );
    if (!visible.$1 || visible.$2.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final fill = scheme.secondary.withValues(alpha: 0.85);
    if (!identical(_cells, visible.$2) ||
        _fill != fill ||
        _border != scheme.onSecondary) {
      _cells = visible.$2;
      _fill = fill;
      _border = scheme.onSecondary;
      _markers = [
        for (final cell in visible.$2)
          Marker(
            point: LatLng(cell.lat, cell.lon),
            width: 22,
            height: 22,
            child: GestureDetector(
              onTap: () => _showStormCellTip(ref, cell),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.onSecondary, width: 1.5),
                ),
              ),
            ),
          ),
      ];
    }
    return MarkerLayer(markers: _markers);
  }
}

/// Timeline scrubber; isolated so autoplay ticks do not rebuild [MapPage].
class RadarScrubber extends ConsumerWidget {
  const RadarScrubber({
    super.key,
    required this.bottomInset,
    required this.fabClearance,
    required this.constrain,
  });

  final double bottomInset;
  final Animation<double> fabClearance;
  final Widget Function(Widget child) constrain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radar = ref.watch(
      radarOverlayProvider.select(
        (s) => (
          showScrubber: s.showScrubber,
          satelliteMode: s.usesSatelliteTimeline,
          frames: s.usesSatelliteTimeline ? s.satelliteFrames : s.frames,
          selectedIndex: s.usesSatelliteTimeline
              ? s.selectedSatelliteIndex
              : s.selectedIndex,
          loading: s.loading || s.alertsLoading,
          autoplay: s.autoplay,
        ),
      ),
    );
    if (!radar.showScrubber) return const SizedBox.shrink();
    final inset = ResponsiveUtils.getResponsivePadding(context);
    return AnimatedBuilder(
      animation: fabClearance,
      builder: (context, _) => Positioned(
        left: inset,
        right: inset,
        bottom: bottomInset + fabClearance.value + inset,
        child: constrain(
          RadarFrameScrubber(
            frames: radar.frames,
            selectedIndex: radar.selectedIndex,
            loading: radar.loading,
            autoplay: radar.autoplay,
            satelliteMode: radar.satelliteMode,
            onSelected: (index) =>
                ref.read(radarOverlayProvider.notifier).selectFrame(index),
            onToggleAutoplay: () =>
                ref.read(radarOverlayProvider.notifier).toggleAutoplay(),
            onOpenLayers: () => RadarLayersSheet.show(context),
          ),
        ),
      ),
    );
  }
}

void _showLightningTip(LibreWxrLightningStrike strike) {
  final parts = <String>[
    if (strike.energy != null)
      '${'radarLightningEnergy'.tr}: ${strike.energy!.toStringAsFixed(0)}',
    if (strike.satellite != null && strike.satellite!.isNotEmpty)
      strike.satellite!,
  ];
  showSnackBar(parts.isEmpty ? 'radarLightning'.tr : parts.join(' · '));
}

void _showStormCellTip(WidgetRef ref, LibreWxrStormCell cell) {
  final status = ref.read(statusDataProvider);
  final speed = cell.motionSpeedKmh == null
      ? null
      : status.getSpeed(cell.motionSpeedKmh!.round());
  final parts = <String>[
    if (cell.maxDbz != null)
      '${'radarCellDbz'.tr}: ${cell.maxDbz!.toStringAsFixed(0)}',
    if (speed != null && speed.isNotEmpty) '${'radarCellSpeed'.tr}: $speed',
    if (cell.region != null && cell.region!.isNotEmpty) cell.region!,
  ];
  showSnackBar(parts.isEmpty ? 'radarCells'.tr : parts.join(' · '));
}
