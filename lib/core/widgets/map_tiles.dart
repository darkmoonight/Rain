import 'dart:io';

import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:http_cache_file_store/http_cache_file_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/url_launcher_util.dart';
import 'package:rain/i18n/tr.dart';

/// Opens the on-disk cache store used for OpenStreetMap tiles.
Future<FileCacheStore> openMapTilesCacheStore() async {
  final dir = await getTemporaryDirectory();
  return FileCacheStore(
    '${dir.path}${Platform.pathSeparator}${AppConstants.mapTilesCacheDir}',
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

/// Expandable OSM attribution (flutter_map v8.4+ replacement for
/// [RichAttributionWidget]).
Widget buildRainMapAttribution({Alignment alignment = Alignment.bottomLeft}) =>
    ExpandableAttributionLayer(
      alignment: alignment,
      expandedBuilder: (context) => Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'openStreetMapContributors'.tr,
              style: TextStyle(
                decoration: TextDecoration.underline,
                decorationColor: DefaultTextStyle.of(context).style.color,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () => openUrl(AppConstants.openStreetMapCopyrightUrl),
            ),
          ],
        ),
      ),
    );
