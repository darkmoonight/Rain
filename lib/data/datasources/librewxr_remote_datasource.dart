import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/http_request.dart';
import 'package:rain/data/datasources/json_isolate_parsers.dart';
import 'package:rain/data/datasources/librewxr_alerts_bbox.dart';
import 'package:rain/domain/entities/radar.dart';

final _trailingSlash = RegExp(r'/$');

/// Fetches LibreWXR weather-maps metadata and bbox GeoJSON overlays.
class LibreWxrRemoteDatasource {
  LibreWxrRemoteDatasource({required this.dio});

  final Dio dio;
  LibreWxrWeatherMaps? _weatherMapsMemory;

  /// Loads weather-maps catalog; on failure falls back to last memory/disk copy.
  Future<LibreWxrWeatherMaps> fetchWeatherMaps() async {
    try {
      final response = await getWithDeadline(
        dio,
        AppConstants.libreWxrWeatherMapsUrl,
        options: Options(responseType: ResponseType.plain),
      );
      final raw = response.data;
      if (raw is! String) {
        throw const FormatException('Expected weather-maps JSON text');
      }
      final maps = await parseRadarMapsPayloadInIsolate(raw);
      _weatherMapsMemory = maps;
      unawaited(_writeWeatherMapsDiskCache(raw));
      return maps;
    } catch (e, stackTrace) {
      debugLogError('LibreWxrRemoteDatasource.fetchWeatherMaps', e, stackTrace);
      final memory = _weatherMapsMemory;
      if (memory != null) return memory;
      final disk = await _readWeatherMapsDiskCache();
      if (disk != null) return disk;
      rethrow;
    }
  }

  /// Applies a WebSocket weather-maps payload without an HTTP round-trip.
  Future<LibreWxrWeatherMaps> applyWeatherMapsJson(
    Map<String, dynamic> json,
  ) async {
    final maps = await parseRadarMapsPayloadInIsolate(json);
    _weatherMapsMemory = maps;
    unawaited(_writeWeatherMapsDiskCache(jsonEncode(json)));
    return maps;
  }

  Future<File> _weatherMapsCacheFile() async {
    final dir = await getTemporaryDirectory();
    return File(
      '${dir.path}${Platform.pathSeparator}'
      '${AppConstants.libreWxrWeatherMapsCacheFile}',
    );
  }

  Future<void> _writeWeatherMapsDiskCache(String json) async {
    try {
      final file = await _weatherMapsCacheFile();
      await file.writeAsString(json);
    } catch (e, st) {
      debugLogError(
        'LibreWxrRemoteDatasource._writeWeatherMapsDiskCache',
        e,
        st,
      );
    }
  }

  Future<LibreWxrWeatherMaps?> _readWeatherMapsDiskCache() async {
    try {
      final file = await _weatherMapsCacheFile();
      if (!await file.exists()) return null;
      final raw = await file.readAsString();
      final maps = await parseRadarMapsPayloadInIsolate(raw);
      _weatherMapsMemory = maps;
      return maps;
    } catch (e, st) {
      debugLogError(
        'LibreWxrRemoteDatasource._readWeatherMapsDiskCache',
        e,
        st,
      );
      return null;
    }
  }

  Future<String> _fetchBboxGeoJson({
    required String url,
    required double west,
    required double south,
    required double east,
    required double north,
    Map<String, String> extraQuery = const {},
    CancelToken? cancelToken,
    required String logTag,
  }) async {
    try {
      final bbox = clampLibreWxrAlertsBbox(
        west: west,
        south: south,
        east: east,
        north: north,
      );
      final uri = Uri.parse(url).replace(
        queryParameters: {
          'bbox':
              '${bbox.west.toStringAsFixed(4)},'
              '${bbox.south.toStringAsFixed(4)},'
              '${bbox.east.toStringAsFixed(4)},'
              '${bbox.north.toStringAsFixed(4)}',
          ...extraQuery,
        },
      );
      final response = await getWithDeadline(
        dio,
        uri.toString(),
        timeout: AppConstants.libreWxrAlertsTimeout,
        cancelToken: cancelToken,
        options: Options(responseType: ResponseType.plain),
      );
      final raw = response.data;
      if (raw is! String) {
        throw const FormatException('Expected GeoJSON text');
      }
      return raw;
    } on DioException catch (e, stackTrace) {
      if (CancelToken.isCancel(e)) rethrow;
      debugLogError(logTag, e, stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      debugLogError(logTag, e, stackTrace);
      rethrow;
    }
  }

  /// Weather alerts for a viewport bbox (clamped; [cancelToken] aborts pans).
  Future<List<LibreWxrAlertFeature>> fetchAlerts({
    required double west,
    required double south,
    required double east,
    required double north,
    CancelToken? cancelToken,
  }) async {
    final bbox = clampLibreWxrAlertsBbox(
      west: west,
      south: south,
      east: east,
      north: north,
    );
    final json = await _fetchBboxGeoJson(
      url: AppConstants.libreWxrAlertsUrl,
      west: west,
      south: south,
      east: east,
      north: north,
      extraQuery: {'simplify': '${libreWxrAlertsSimplifyForBbox(bbox)}'},
      cancelToken: cancelToken,
      logTag: 'LibreWxrRemoteDatasource.fetchAlerts',
    );
    return parseRadarAlertsPayloadInIsolate(json);
  }

  Future<List<LibreWxrLightningStrike>> fetchLightning({
    required double west,
    required double south,
    required double east,
    required double north,
    CancelToken? cancelToken,
  }) async {
    final json = await _fetchBboxGeoJson(
      url: AppConstants.libreWxrLightningUrl,
      west: west,
      south: south,
      east: east,
      north: north,
      extraQuery: {'limit': '${AppConstants.libreWxrLightningLimit}'},
      cancelToken: cancelToken,
      logTag: 'LibreWxrRemoteDatasource.fetchLightning',
    );
    return parseRadarLightningPayloadInIsolate(json);
  }

  Future<List<LibreWxrStormCell>> fetchStormCells({
    required double west,
    required double south,
    required double east,
    required double north,
    CancelToken? cancelToken,
  }) async {
    final json = await _fetchBboxGeoJson(
      url: AppConstants.libreWxrStormCellsUrl,
      west: west,
      south: south,
      east: east,
      north: north,
      cancelToken: cancelToken,
      logTag: 'LibreWxrRemoteDatasource.fetchStormCells',
    );
    final cells = await parseRadarStormCellsPayloadInIsolate(json);
    if (cells.length <= AppConstants.libreWxrStormCellsLimit) return cells;
    return cells.sublist(0, AppConstants.libreWxrStormCellsLimit);
  }

  /// Radar tile URL; query is appended manually so `{z}/{x}/{y}` stay unencoded.
  static String tileUrlTemplate({
    required String host,
    required LibreWxrRadarFrame frame,
    int colorSchemeId = AppConstants.libreWxrRadarColorSchemeId,
    int tileSize = AppConstants.libreWxrRadarTileSize,
    String ext = AppConstants.libreWxrRadarTileExt,
    bool smooth = true,
    bool snow = true,
    String? arrows,
    String? cells,
    String? lightning,
  }) {
    final base = host.replaceAll(_trailingSlash, '');
    final path = frame.path.startsWith('/') ? frame.path : '/${frame.path}';
    final smoothFlag = smooth ? 1 : 0;
    final snowFlag = snow ? 1 : 0;
    final url =
        '$base$path/$tileSize/{z}/{x}/{y}/$colorSchemeId/'
        '${smoothFlag}_$snowFlag.$ext';
    final query = <String>[
      if (arrows != null && arrows.isNotEmpty) 'arrows=$arrows',
      if (cells != null && cells.isNotEmpty) 'cells=$cells',
      if (lightning != null && lightning.isNotEmpty) 'lightning=$lightning',
    ];
    if (query.isEmpty) return url;
    return '$url?${query.join('&')}';
  }

  static String satelliteUrlTemplate({
    required String host,
    required LibreWxrRadarFrame frame,
    int tileSize = AppConstants.libreWxrRadarTileSize,
    String ext = AppConstants.libreWxrRadarTileExt,
  }) {
    final base = host.replaceAll(_trailingSlash, '');
    final path = frame.path.startsWith('/') ? frame.path : '/${frame.path}';
    return '$base$path/$tileSize/{z}/{x}/{y}/0/0_0.$ext';
  }

  /// Coverage mask tiles (where radar data exists). Always PNG per LibreWXR docs.
  static String coverageUrlTemplate({
    String host = AppConstants.libreWxrDefaultTileHost,
    int tileSize = AppConstants.libreWxrRadarTileSize,
  }) {
    final base = host.replaceAll(_trailingSlash, '');
    return '$base/v2/coverage/0/$tileSize/{z}/{x}/{y}/0/0_0.'
        '${AppConstants.libreWxrCoverageTileExt}';
  }
}
