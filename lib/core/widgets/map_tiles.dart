import 'dart:io';

import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:http_cache_file_store/http_cache_file_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:latlong2/latlong.dart';
import 'package:rain/core/utils/url_launcher_util.dart';
import 'package:rain/domain/entities/radar.dart';
import 'package:rain/i18n/tr.dart';

/// On-disk cache for OpenStreetMap tiles.
Future<FileCacheStore> openMapTilesCacheStore() async {
  final dir = await getTemporaryDirectory();
  return FileCacheStore(
    '${dir.path}${Platform.pathSeparator}${AppConstants.mapTilesCacheDir}',
  );
}

/// On-disk cache for LibreWXR radar / satellite / coverage tiles.
Future<FileCacheStore> openRadarTilesCacheStore() async {
  final dir = await getTemporaryDirectory();
  return FileCacheStore(
    '${dir.path}${Platform.pathSeparator}${AppConstants.libreWxrRadarCacheDir}',
  );
}

final _osmTileProviders = Expando<CachedTileProvider>();
final _radarTileProviders = Expando<CachedTileProvider>();

CachedTileProvider? _osmTileProvider(CacheStore? cacheStore) {
  if (cacheStore == null) return null;
  return _osmTileProviders[cacheStore] ??= CachedTileProvider(
    store: cacheStore,
    maxStale: AppConstants.mapTileCacheDays,
  );
}

CachedTileProvider? _radarTileProvider(CacheStore? cacheStore) {
  if (cacheStore == null) return null;
  return _radarTileProviders[cacheStore] ??= CachedTileProvider(
    store: cacheStore,
    maxStale: AppConstants.libreWxrRadarTileCacheTtl,
  );
}

/// OpenStreetMap base [TileLayer].
TileLayer buildRainMapTileLayer({CacheStore? cacheStore}) => TileLayer(
  urlTemplate: AppConstants.mapTileUrlTemplate,
  userAgentPackageName: AppConstants.mapUserAgentPackageName,
  tileProvider: _osmTileProvider(cacheStore),
);

/// Semi-transparent LibreWXR radar [TileLayer] for [frame].
TileLayer buildLibreWxrRadarTileLayer({
  required String urlTemplate,
  CacheStore? cacheStore,
}) => TileLayer(
  // Stable key avoids remount flicker during autoplay frame changes.
  key: const ValueKey('librewxr-radar'),
  urlTemplate: urlTemplate,
  userAgentPackageName: AppConstants.mapUserAgentPackageName,
  tileDisplay: const TileDisplay.instantaneous(
    opacity: AppConstants.libreWxrRadarOpacity,
  ),
  tileProvider: _radarTileProvider(cacheStore),
);

/// Semi-transparent LibreWXR satellite [TileLayer] for [frame].
TileLayer buildLibreWxrSatelliteTileLayer({
  required String urlTemplate,
  CacheStore? cacheStore,
}) => TileLayer(
  key: const ValueKey('librewxr-satellite'),
  urlTemplate: urlTemplate,
  userAgentPackageName: AppConstants.mapUserAgentPackageName,
  tileDisplay: const TileDisplay.instantaneous(
    opacity: AppConstants.libreWxrSatelliteOpacity,
  ),
  tileProvider: _radarTileProvider(cacheStore),
);

/// Semi-transparent LibreWXR coverage mask [TileLayer].
TileLayer buildLibreWxrCoverageTileLayer({
  required String urlTemplate,
  CacheStore? cacheStore,
}) => TileLayer(
  key: const ValueKey('librewxr-coverage'),
  urlTemplate: urlTemplate,
  userAgentPackageName: AppConstants.mapUserAgentPackageName,
  tileDisplay: const TileDisplay.instantaneous(
    opacity: AppConstants.libreWxrCoverageOpacity,
  ),
  tileProvider: _radarTileProvider(cacheStore),
);

/// Alert polygons; [hitValue] is the alert feature.
List<Polygon<LibreWxrAlertFeature>> buildLibreWxrAlertPolygons({
  required List<LibreWxrAlertFeature> alerts,
  required Color fill,
  required Color border,
}) => [
  for (final alert in alerts)
    Polygon<LibreWxrAlertFeature>(
      points: [for (final point in alert.ring) LatLng(point[1], point[0])],
      color: fill,
      borderColor: border,
      borderStrokeWidth: 1.5,
      hitValue: alert,
    ),
];

/// Applies the shared dark-mode color filter when [isDark] is true.
Widget buildRainMapDarkModeFilter({
  required bool isDark,
  required Widget child,
}) {
  if (!isDark) return child;
  return ColorFiltered(
    colorFilter: const ColorFilter.matrix(
      AppConstants.mapDarkColorFilterMatrix,
    ),
    child: child,
  );
}

/// Expandable OSM attribution with optional LibreWXR / lightning credits.
Widget buildRainMapAttribution({
  Alignment alignment = Alignment.bottomLeft,
  bool includeLibreWxr = false,
  bool includeLightning = false,
}) => _RainMapAttribution(
  alignment: alignment,
  includeLibreWxr: includeLibreWxr,
  includeLightning: includeLightning,
);

class _RainMapAttribution extends StatefulWidget {
  const _RainMapAttribution({
    required this.alignment,
    required this.includeLibreWxr,
    required this.includeLightning,
  });

  final Alignment alignment;
  final bool includeLibreWxr;
  final bool includeLightning;

  @override
  State<_RainMapAttribution> createState() => _RainMapAttributionState();
}

class _RainMapAttributionState extends State<_RainMapAttribution> {
  late final TapGestureRecognizer _osmRecognizer;
  late final TapGestureRecognizer _radarRecognizer;
  late final TapGestureRecognizer _sourcesRecognizer;

  @override
  void initState() {
    super.initState();
    _osmRecognizer = TapGestureRecognizer()
      ..onTap = () => openUrl(AppConstants.openStreetMapCopyrightUrl);
    _radarRecognizer = TapGestureRecognizer()
      ..onTap = () => openUrl(AppConstants.libreWxrSiteUrl);
    _sourcesRecognizer = TapGestureRecognizer()
      ..onTap = () => openUrl(AppConstants.libreWxrDataSourcesUrl);
  }

  @override
  void dispose() {
    _osmRecognizer.dispose();
    _radarRecognizer.dispose();
    _sourcesRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExpandableAttributionLayer(
      alignment: widget.alignment,
      expandedBuilder: (context) {
        final color = DefaultTextStyle.of(context).style.color;
        final linkStyle = TextStyle(
          decoration: TextDecoration.underline,
          decorationColor: color,
        );
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'openStreetMapContributors'.tr,
                style: linkStyle,
                recognizer: _osmRecognizer,
              ),
              if (widget.includeLibreWxr) ...[
                const TextSpan(text: '\n'),
                TextSpan(
                  text: 'radarAttribution'.tr,
                  style: linkStyle,
                  recognizer: _radarRecognizer,
                ),
                const TextSpan(text: '\n'),
                TextSpan(
                  text: 'radarDataSources'.tr,
                  style: linkStyle,
                  recognizer: _sourcesRecognizer,
                ),
                const TextSpan(text: '\n'),
                TextSpan(text: 'radarDataSourcesNote'.tr),
              ],
              if (widget.includeLightning) ...[
                const TextSpan(text: '\n'),
                TextSpan(text: 'radarLightningAttribution'.tr),
              ],
            ],
          ),
        );
      },
    );
  }
}
