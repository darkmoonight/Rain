import 'dart:async';

import 'package:dio/dio.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/data/datasources/librewxr_remote_datasource.dart';
import 'package:rain/data/datasources/librewxr_ws_client.dart';
import 'package:rain/domain/entities/radar.dart';
import 'package:rain/domain/repositories/radar_repository.dart';

/// LibreWXR implementation of [RadarRepository].
class LibreWxrRadarRepository implements RadarRepository {
  LibreWxrRadarRepository(this._remote);

  final LibreWxrRemoteDatasource _remote;
  LibreWxrWsClient? _ws;
  StreamController<RadarMapsUpdate>? _live;
  int _mapsGeneration = 0;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) throw const RadarRequestCancelled();
      rethrow;
    }
  }

  CancelToken? _dioToken(RadarCancelToken? cancel) {
    if (cancel == null) return null;
    final token = CancelToken();
    cancel.onCancel(() {
      if (!token.isCancelled) token.cancel(cancel.reason);
    });
    return token;
  }

  @override
  Future<LibreWxrWeatherMaps> fetchMaps() => _remote.fetchWeatherMaps();

  @override
  Future<LibreWxrWeatherMaps> applyMapsJson(Map<String, dynamic> json) =>
      _remote.applyWeatherMapsJson(json);

  @override
  Future<List<LibreWxrAlertFeature>> fetchAlerts(
    RadarBbox bbox, {
    RadarCancelToken? cancel,
  }) => _guard(
    () => _remote.fetchAlerts(
      west: bbox.west,
      south: bbox.south,
      east: bbox.east,
      north: bbox.north,
      cancelToken: _dioToken(cancel),
    ),
  );

  @override
  Future<List<LibreWxrLightningStrike>> fetchLightning(
    RadarBbox bbox, {
    RadarCancelToken? cancel,
  }) => _guard(
    () => _remote.fetchLightning(
      west: bbox.west,
      south: bbox.south,
      east: bbox.east,
      north: bbox.north,
      cancelToken: _dioToken(cancel),
    ),
  );

  @override
  Future<List<LibreWxrStormCell>> fetchStormCells(
    RadarBbox bbox, {
    RadarCancelToken? cancel,
  }) => _guard(
    () => _remote.fetchStormCells(
      west: bbox.west,
      south: bbox.south,
      east: bbox.east,
      north: bbox.north,
      cancelToken: _dioToken(cancel),
    ),
  );

  @override
  Stream<RadarMapsUpdate> liveUpdates() {
    final existing = _live;
    if (existing != null && !existing.isClosed) return existing.stream;
    // Closed from [stopLiveUpdates] when the last listener leaves.
    // ignore: close_sinks
    final controller = StreamController<RadarMapsUpdate>.broadcast(
      onListen: _startSocket,
      onCancel: stopLiveUpdates,
    );
    _live = controller;
    return controller.stream;
  }

  void _startSocket() {
    _ws ??= LibreWxrWsClient(
      onPayload: (topic, data) {
        if (topic != 'weather-maps') return;
        final generation = ++_mapsGeneration;
        unawaited(() async {
          try {
            final maps = await applyMapsJson(data);
            if (generation != _mapsGeneration) return;
            final live = _live;
            if (live != null && !live.isClosed) {
              live.add(RadarMapsUpdate(maps));
            }
          } catch (e, st) {
            debugLogError('LibreWxrRadarRepository.applyMapsJson', e, st);
          }
        }());
      },
    );
    _ws!.start();
  }

  @override
  void stopLiveUpdates() {
    _mapsGeneration++;
    _ws?.stop();
    final live = _live;
    _live = null;
    if (live != null && !live.isClosed) {
      unawaited(live.close());
    }
  }

  @override
  String radarTileUrl({
    required String host,
    required LibreWxrRadarFrame frame,
    int colorSchemeId = AppConstants.libreWxrRadarColorSchemeId,
    int tileSize = AppConstants.libreWxrRadarTileSize,
    bool smooth = true,
    bool snow = true,
    String? arrows,
    String? cells,
    String? lightning,
  }) => LibreWxrRemoteDatasource.tileUrlTemplate(
    host: host,
    frame: frame,
    colorSchemeId: colorSchemeId,
    tileSize: tileSize,
    smooth: smooth,
    snow: snow,
    arrows: arrows,
    cells: cells,
    lightning: lightning,
  );

  @override
  String satelliteTileUrl({
    required String host,
    required LibreWxrRadarFrame frame,
    int tileSize = AppConstants.libreWxrRadarTileSize,
  }) => LibreWxrRemoteDatasource.satelliteUrlTemplate(
    host: host,
    frame: frame,
    tileSize: tileSize,
  );

  @override
  String coverageTileUrl({
    required String host,
    int tileSize = AppConstants.libreWxrRadarTileSize,
  }) => LibreWxrRemoteDatasource.coverageUrlTemplate(
    host: host,
    tileSize: tileSize,
  );
}
