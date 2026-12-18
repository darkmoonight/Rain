import 'dart:io';

import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:http_cache_file_store/http_cache_file_store.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/url_launcher_util.dart';
import 'package:rain/data/datasources/librewxr_remote_datasource.dart';
import 'package:rain/data/models/librewxr_weather_maps.dart';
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

CachedTileProvider? _radarTileProvider(CacheStore? cacheStore) {
  if (cacheStore == null) return null;
  return CachedTileProvider(
    store: cacheStore,
    maxStale: AppConstants.libreWxrRadarTileCacheTtl,
  );
}

/// OpenStreetMap base [TileLayer].
TileLayer buildRainMapTileLayer({CacheStore? cacheStore}) => TileLayer(
  urlTemplate: AppConstants.mapTileUrlTemplate,
  userAgentPackageName: AppConstants.mapUserAgentPackageName,
  tileProvider: cacheStore == null
      ? null
      : CachedTileProvider(
          store: cacheStore,
          maxStale: AppConstants.mapTileCacheDays,
        ),
);

/// Semi-transparent LibreWXR radar [TileLayer] for [frame].
TileLayer buildLibreWxrRadarTileLayer({
  required String host,
  required LibreWxrRadarFrame frame,
  CacheStore? cacheStore,
  int colorSchemeId = AppConstants.libreWxrRadarColorSchemeId,
  int tileSize = AppConstants.libreWxrRadarTileSize,
  String ext = AppConstants.libreWxrRadarTileExt,
  bool smooth = true,
  bool snow = true,
  String? arrows,
  String? cells,
  String? lightning,
}) => TileLayer(
  // Stable key avoids remount flicker during autoplay frame changes.
  key: const ValueKey('librewxr-radar'),
  urlTemplate: LibreWxrRemoteDatasource.tileUrlTemplate(
    host: host,
    frame: frame,
    colorSchemeId: colorSchemeId,
    tileSize: tileSize,
    ext: ext,
    smooth: smooth,
    snow: snow,
    arrows: arrows,
    cells: cells,
    lightning: lightning,
  ),
  userAgentPackageName: AppConstants.mapUserAgentPackageName,
  tileDisplay: const TileDisplay.instantaneous(
    opacity: AppConstants.libreWxrRadarOpacity,
  ),
  tileProvider: _radarTileProvider(cacheStore),
);

/// Semi-transparent LibreWXR satellite [TileLayer] for [frame].
TileLayer buildLibreWxrSatelliteTileLayer({
  required String host,
  required LibreWxrRadarFrame frame,
  CacheStore? cacheStore,
  int tileSize = AppConstants.libreWxrRadarTileSize,
  String ext = AppConstants.libreWxrRadarTileExt,
}) => TileLayer(
  key: const ValueKey('librewxr-satellite'),
  urlTemplate: LibreWxrRemoteDatasource.satelliteUrlTemplate(
    host: host,
    frame: frame,
    tileSize: tileSize,
    ext: ext,
  ),
  userAgentPackageName: AppConstants.mapUserAgentPackageName,
  tileDisplay: const TileDisplay.instantaneous(
    opacity: AppConstants.libreWxrSatelliteOpacity,
  ),
  tileProvider: _radarTileProvider(cacheStore),
);

/// Semi-transparent LibreWXR coverage mask [TileLayer].
TileLayer buildLibreWxrCoverageTileLayer({
  String host = AppConstants.libreWxrDefaultTileHost,
  CacheStore? cacheStore,
  int tileSize = AppConstants.libreWxrRadarTileSize,
}) => TileLayer(
  key: const ValueKey('librewxr-coverage'),
  urlTemplate: LibreWxrRemoteDatasource.coverageUrlTemplate(
    host: host,
    tileSize: tileSize,
  ),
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
}) => ExpandableAttributionLayer(
  alignment: alignment,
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
            recognizer: TapGestureRecognizer()
              ..onTap = () => openUrl(AppConstants.openStreetMapCopyrightUrl),
          ),
          if (includeLibreWxr) ...[
            const TextSpan(text: '\n'),
            TextSpan(
              text: 'radarAttribution'.tr,
              style: linkStyle,
              recognizer: TapGestureRecognizer()
                ..onTap = () => openUrl(AppConstants.libreWxrSiteUrl),
            ),
            const TextSpan(text: '\n'),
            TextSpan(
              text: 'radarDataSources'.tr,
              style: linkStyle,
              recognizer: TapGestureRecognizer()
                ..onTap = () => openUrl(AppConstants.libreWxrDataSourcesUrl),
            ),
            const TextSpan(text: '\n'),
            TextSpan(text: 'radarDataSourcesNote'.tr),
          ],
          if (includeLightning) ...[
            const TextSpan(text: '\n'),
            TextSpan(text: 'radarLightningAttribution'.tr),
          ],
        ],
      ),
    );
  },
);
