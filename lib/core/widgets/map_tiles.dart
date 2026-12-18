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

/// Opens the on-disk cache store used for OpenStreetMap tiles.
Future<FileCacheStore> openMapTilesCacheStore() async {
  final dir = await getTemporaryDirectory();
  return FileCacheStore(
    '${dir.path}${Platform.pathSeparator}${AppConstants.mapTilesCacheDir}',
  );
}

/// Opens a short-lived cache store for LibreWXR radar tiles.
Future<FileCacheStore> openRadarTilesCacheStore() async {
  final dir = await getTemporaryDirectory();
  return FileCacheStore(
    '${dir.path}${Platform.pathSeparator}${AppConstants.libreWxrRadarCacheDir}',
  );
}

/// Builds the standard OpenStreetMap [TileLayer] for Rain map screens.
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

/// Builds a semi-transparent LibreWXR radar [TileLayer] for [frame].
TileLayer buildLibreWxrRadarTileLayer({
  required String host,
  required LibreWxrRadarFrame frame,
  CacheStore? cacheStore,
  int colorSchemeId = AppConstants.libreWxrRadarColorSchemeId,
  bool smooth = true,
  bool snow = true,
  String? arrows,
  String? cells,
  String? lightning,
}) => TileLayer(
  // Stable key: remounting on every frame path caused autoplay flicker.
  key: const ValueKey('librewxr-radar'),
  urlTemplate: LibreWxrRemoteDatasource.tileUrlTemplate(
    host: host,
    frame: frame,
    colorSchemeId: colorSchemeId,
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
  tileProvider: cacheStore == null
      ? null
      : CachedTileProvider(
          store: cacheStore,
          maxStale: AppConstants.libreWxrRadarTileCacheTtl,
        ),
);

/// Builds a semi-transparent LibreWXR satellite [TileLayer] for [frame].
TileLayer buildLibreWxrSatelliteTileLayer({
  required String host,
  required LibreWxrRadarFrame frame,
  CacheStore? cacheStore,
}) => TileLayer(
  key: const ValueKey('librewxr-satellite'),
  urlTemplate: LibreWxrRemoteDatasource.satelliteUrlTemplate(
    host: host,
    frame: frame,
  ),
  userAgentPackageName: AppConstants.mapUserAgentPackageName,
  tileDisplay: const TileDisplay.instantaneous(
    opacity: AppConstants.libreWxrSatelliteOpacity,
  ),
  tileProvider: cacheStore == null
      ? null
      : CachedTileProvider(
          store: cacheStore,
          maxStale: AppConstants.libreWxrRadarTileCacheTtl,
        ),
);

/// Builds alert polygons for [alerts]; [hitValue] is the alert itself.
List<Polygon<LibreWxrAlertFeature>> buildLibreWxrAlertPolygons({
  required List<LibreWxrAlertFeature> alerts,
  required Color fill,
  required Color border,
}) => [
  for (final alert in alerts)
    Polygon<LibreWxrAlertFeature>(
      points: [
        for (final point in alert.ring) LatLng(point[1], point[0]),
      ],
      color: fill,
      borderColor: border,
      borderStrokeWidth: 1.5,
      hitValue: alert,
    ),
];

/// Wraps [child] with the shared dark-mode color filter when [isDark] is true.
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

/// Expandable OSM attribution, optionally with LibreWXR / lightning credits.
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
