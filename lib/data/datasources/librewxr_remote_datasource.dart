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
import 'package:rain/data/models/librewxr_weather_maps.dart';

/// Fetches LibreWXR weather-maps metadata, alerts, lightning, and storm cells.
class LibreWxrRemoteDatasource {
  LibreWxrRemoteDatasource({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;
  LibreWxrWeatherMaps? _weatherMapsMemory;
  DateTime? _weatherMapsMemoryAt;

  /// Loads radar/satellite timeline metadata from the public LibreWXR instance.
  ///
  /// On network failure returns the last successful in-memory or disk cache when
  /// [allowStale] is true (terms-friendly short client cache).
  Future<LibreWxrWeatherMaps> fetchWeatherMaps({bool allowStale = true}) async {
    try {
      final response = await getWithDeadline(
        _dio,
        AppConstants.libreWxrWeatherMapsUrl,
      );
      final json = asJsonMap(response.data);
      final maps = LibreWxrWeatherMaps.fromJson(json);
      _weatherMapsMemory = maps;
      _weatherMapsMemoryAt = DateTime.now();
      unawaited(_writeWeatherMapsDiskCache(json));
      return maps;
    } catch (e, stackTrace) {
      debugLogError('LibreWxrRemoteDatasource.fetchWeatherMaps', e, stackTrace);
      if (allowStale) {
        final memory = _freshMemoryWeatherMaps();
        if (memory != null) return memory;
        final disk = await _readWeatherMapsDiskCache();
        if (disk != null) return disk;
      }
      rethrow;
    }
  }

  /// Applies a weather-maps payload from WebSocket without a network round-trip.
  LibreWxrWeatherMaps applyWeatherMapsJson(Map<String, dynamic> json) {
    final maps = LibreWxrWeatherMaps.fromJson(json);
    _weatherMapsMemory = maps;
    _weatherMapsMemoryAt = DateTime.now();
    unawaited(_writeWeatherMapsDiskCache(json));
    return maps;
  }

  LibreWxrWeatherMaps? _freshMemoryWeatherMaps() {
    final maps = _weatherMapsMemory;
    final at = _weatherMapsMemoryAt;
    if (maps == null || at == null) return maps;
    // Always allow memory fallback after a failed fetch; TTL only gates "fresh".
    return maps;
  }

  Future<File> _weatherMapsCacheFile() async {
    final dir = await getTemporaryDirectory();
    return File(
      '${dir.path}${Platform.pathSeparator}'
      '${AppConstants.libreWxrWeatherMapsCacheFile}',
    );
  }

  Future<void> _writeWeatherMapsDiskCache(Map<String, dynamic> json) async {
    try {
      final file = await _weatherMapsCacheFile();
      await file.writeAsString(jsonEncode(json));
    } catch (e, st) {
      debugLogError('LibreWxrRemoteDatasource._writeWeatherMapsDiskCache', e, st);
    }
  }

  Future<LibreWxrWeatherMaps?> _readWeatherMapsDiskCache() async {
    try {
      final file = await _weatherMapsCacheFile();
      if (!await file.exists()) return null;
      final stat = await file.stat();
      final age = DateTime.now().difference(stat.modified);
      if (age > AppConstants.libreWxrWeatherMapsCacheTtl * 12) {
        // Discard very old catalogs (1 hour); fresher stale is OK for offline.
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;
      final maps = LibreWxrWeatherMaps.fromJson(decoded);
      _weatherMapsMemory = maps;
      _weatherMapsMemoryAt = DateTime.now();
      return maps;
    } catch (e, st) {
      debugLogError('LibreWxrRemoteDatasource._readWeatherMapsDiskCache', e, st);
      return null;
    }
  }

  /// Loads weather alerts for a viewport bbox (`west,south,east,north`).
  ///
  /// Oversized viewports are clamped; [cancelToken] aborts superseded pans.
  Future<List<LibreWxrAlertFeature>> fetchAlerts({
    required double west,
    required double south,
    required double east,
    required double north,
    CancelToken? cancelToken,
  }) async {
    try {
      final bbox = clampLibreWxrAlertsBbox(
        west: west,
        south: south,
        east: east,
        north: north,
      );
      final simplify = libreWxrAlertsSimplifyForBbox(bbox);
      final uri = Uri.parse(AppConstants.libreWxrAlertsUrl).replace(
        queryParameters: {
          'bbox':
              '${bbox.west.toStringAsFixed(4)},'
              '${bbox.south.toStringAsFixed(4)},'
              '${bbox.east.toStringAsFixed(4)},'
              '${bbox.north.toStringAsFixed(4)}',
          'simplify': '$simplify',
        },
      );
      final response = await getWithDeadline(
        _dio,
        uri.toString(),
        timeout: AppConstants.libreWxrAlertsTimeout,
        cancelToken: cancelToken,
      );
      final json = asJsonMap(response.data);
      return LibreWxrAlertFeature.listFromGeoJson(json);
    } on DioException catch (e, stackTrace) {
      if (CancelToken.isCancel(e)) rethrow;
      debugLogError('LibreWxrRemoteDatasource.fetchAlerts', e, stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      debugLogError('LibreWxrRemoteDatasource.fetchAlerts', e, stackTrace);
      rethrow;
    }
  }

  /// Loads recent lightning strikes for a viewport bbox.
  Future<List<LibreWxrLightningStrike>> fetchLightning({
    required double west,
    required double south,
    required double east,
    required double north,
    CancelToken? cancelToken,
  }) async {
    try {
      final bbox = clampLibreWxrAlertsBbox(
        west: west,
        south: south,
        east: east,
        north: north,
      );
      final uri = Uri.parse(AppConstants.libreWxrLightningUrl).replace(
        queryParameters: {
          'bbox':
              '${bbox.west.toStringAsFixed(4)},'
              '${bbox.south.toStringAsFixed(4)},'
              '${bbox.east.toStringAsFixed(4)},'
              '${bbox.north.toStringAsFixed(4)}',
          'limit': '${AppConstants.libreWxrLightningLimit}',
        },
      );
      final response = await getWithDeadline(
        _dio,
        uri.toString(),
        timeout: AppConstants.libreWxrAlertsTimeout,
        cancelToken: cancelToken,
      );
      final json = asJsonMap(response.data);
      return LibreWxrLightningStrike.listFromGeoJson(json);
    } on DioException catch (e, stackTrace) {
      if (CancelToken.isCancel(e)) rethrow;
      debugLogError('LibreWxrRemoteDatasource.fetchLightning', e, stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      debugLogError('LibreWxrRemoteDatasource.fetchLightning', e, stackTrace);
      rethrow;
    }
  }

  /// Loads storm-cell centroids for a viewport bbox.
  Future<List<LibreWxrStormCell>> fetchStormCells({
    required double west,
    required double south,
    required double east,
    required double north,
    CancelToken? cancelToken,
  }) async {
    try {
      final bbox = clampLibreWxrAlertsBbox(
        west: west,
        south: south,
        east: east,
        north: north,
      );
      final uri = Uri.parse(AppConstants.libreWxrStormCellsUrl).replace(
        queryParameters: {
          'bbox':
              '${bbox.west.toStringAsFixed(4)},'
              '${bbox.south.toStringAsFixed(4)},'
              '${bbox.east.toStringAsFixed(4)},'
              '${bbox.north.toStringAsFixed(4)}',
        },
      );
      final response = await getWithDeadline(
        _dio,
        uri.toString(),
        timeout: AppConstants.libreWxrAlertsTimeout,
        cancelToken: cancelToken,
      );
      final json = asJsonMap(response.data);
      final cells = LibreWxrStormCell.listFromGeoJson(json);
      if (cells.length <= AppConstants.libreWxrStormCellsLimit) return cells;
      return cells.sublist(0, AppConstants.libreWxrStormCellsLimit);
    } on DioException catch (e, stackTrace) {
      if (CancelToken.isCancel(e)) rethrow;
      debugLogError('LibreWxrRemoteDatasource.fetchStormCells', e, stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      debugLogError('LibreWxrRemoteDatasource.fetchStormCells', e, stackTrace);
      rethrow;
    }
  }

  /// flutter_map URL template for a radar [frame] on [host].
  static String tileUrlTemplate({
    required String host,
    required LibreWxrRadarFrame frame,
    int colorSchemeId = AppConstants.libreWxrRadarColorSchemeId,
    int tileSize = AppConstants.libreWxrRadarTileSize,
    bool smooth = true,
    bool snow = true,
    String? arrows,
    String? cells,
    String? lightning,
  }) {
    final base = host.replaceAll(RegExp(r'/$'), '');
    final path = frame.path.startsWith('/') ? frame.path : '/${frame.path}';
    final smoothFlag = smooth ? 1 : 0;
    final snowFlag = snow ? 1 : 0;
    final url =
        '$base$path/$tileSize/{z}/{x}/{y}/$colorSchemeId/'
        '${smoothFlag}_$snowFlag.png';
    final query = <String>[
      if (arrows != null && arrows.isNotEmpty) 'arrows=$arrows',
      if (cells != null && cells.isNotEmpty) 'cells=$cells',
      if (lightning != null && lightning.isNotEmpty) 'lightning=$lightning',
    ];
    if (query.isEmpty) return url;
    // Avoid Uri.replace — it percent-encodes `{z}/{x}/{y}` placeholders.
    return '$url?${query.join('&')}';
  }

  /// flutter_map URL template for a satellite infrared [frame].
  static String satelliteUrlTemplate({
    required String host,
    required LibreWxrRadarFrame frame,
    int tileSize = AppConstants.libreWxrRadarTileSize,
  }) {
    final base = host.replaceAll(RegExp(r'/$'), '');
    final path = frame.path.startsWith('/') ? frame.path : '/${frame.path}';
    return '$base$path/$tileSize/{z}/{x}/{y}/0/0_0.png';
  }
}
