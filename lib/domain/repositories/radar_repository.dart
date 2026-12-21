import 'package:rain/domain/entities/radar.dart';

/// Port for LibreWXR radar catalog, overlays, live updates, and tile URLs.
abstract class RadarRepository {
  Future<LibreWxrWeatherMaps> fetchMaps();

  Future<LibreWxrWeatherMaps> applyMapsJson(Map<String, dynamic> json);

  Future<List<LibreWxrAlertFeature>> fetchAlerts(
    RadarBbox bbox, {
    RadarCancelToken? cancel,
  });

  Future<List<LibreWxrLightningStrike>> fetchLightning(
    RadarBbox bbox, {
    RadarCancelToken? cancel,
  });

  Future<List<LibreWxrStormCell>> fetchStormCells(
    RadarBbox bbox, {
    RadarCancelToken? cancel,
  });

  /// Weather-maps snapshots. Starts the socket on listen and stops on cancel.
  Stream<RadarMapsUpdate> liveUpdates();

  void stopLiveUpdates();

  String radarTileUrl({
    required String host,
    required LibreWxrRadarFrame frame,
    int colorSchemeId,
    int tileSize,
    bool smooth,
    bool snow,
    String? arrows,
    String? cells,
    String? lightning,
  });

  String satelliteTileUrl({
    required String host,
    required LibreWxrRadarFrame frame,
    int tileSize,
  });

  String coverageTileUrl({required String host, int tileSize});
}
