import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/domain/entities/radar.dart';

final _trailingSlash = RegExp(r'/$');
final _framePathPattern = RegExp(r'^/v2/[a-z_]+/\d+$');

/// True when [path] is a LibreWXR tile prefix such as `/v2/radar/1773030600`.
bool isSafeLibreWxrFramePath(String path) => _framePathPattern.hasMatch(path);

/// Accepts an https LibreWXR host, otherwise the default public tile host.
String sanitizeLibreWxrHost(Object? raw) {
  if (raw is! String) return AppConstants.libreWxrDefaultTileHost;
  final host = raw.trim().replaceAll(_trailingSlash, '');
  final uri = Uri.tryParse(host);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    return AppConstants.libreWxrDefaultTileHost;
  }
  final name = uri.host.toLowerCase();
  if (name == 'librewxr.net' || name.endsWith('.librewxr.net')) {
    return 'https://$name';
  }
  return AppConstants.libreWxrDefaultTileHost;
}

LibreWxrRadarFrame? radarFrameFromJson(
  Map<String, dynamic> json, {
  bool isNowcast = false,
}) {
  final time = json['time'];
  final path = json['path'];
  if (time is! num || path is! String) return null;
  if (!isSafeLibreWxrFramePath(path)) return null;
  return LibreWxrRadarFrame(
    time: time.toInt(),
    path: path,
    isNowcast: isNowcast,
  );
}

LibreWxrColorScheme? radarColorSchemeFromJson(Map<String, dynamic> json) {
  final id = json['id'];
  if (id is! num) return null;
  final name = json['name'];
  return LibreWxrColorScheme(
    id: id.toInt(),
    name: name is String && name.isNotEmpty ? name : 'Palette ${id.toInt()}',
  );
}

/// Parses LibreWXR weather-maps JSON into a domain catalog.
LibreWxrWeatherMaps radarMapsFromJson(Map<String, dynamic> json) {
  final radar = json['radar'];
  final radarMap = radar is Map<String, dynamic> ? radar : const {};
  List<LibreWxrRadarFrame> frames(String key, {required bool isNowcast}) {
    final raw = radarMap[key];
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map<String, dynamic>)
          ?radarFrameFromJson(item, isNowcast: isNowcast),
    ];
  }

  final schemesRaw = radarMap['colorSchemes'];
  final colorSchemes = <LibreWxrColorScheme>[
    if (schemesRaw is List)
      for (final item in schemesRaw)
        if (item is Map<String, dynamic>) ?radarColorSchemeFromJson(item),
  ];

  final satellite = json['satellite'];
  final satelliteMap = satellite is Map<String, dynamic>
      ? satellite
      : const <String, dynamic>{};
  final infraredRaw = satelliteMap['infrared'];
  final satelliteInfrared = <LibreWxrRadarFrame>[
    if (infraredRaw is List)
      for (final item in infraredRaw)
        if (item is Map<String, dynamic>) ?radarFrameFromJson(item),
  ];

  return LibreWxrWeatherMaps(
    host: sanitizeLibreWxrHost(json['host']),
    past: frames('past', isNowcast: false),
    nowcast: frames('nowcast', isNowcast: true),
    colorSchemes: colorSchemes,
    satelliteInfrared: satelliteInfrared,
  );
}

Map<String, dynamic> _propsMap(Map<String, dynamic> feature) {
  final props = feature['properties'];
  return props is Map<String, dynamic> ? props : const <String, dynamic>{};
}

({double lon, double lat}) _pointLonLat(Map<String, dynamic> feature) {
  final geometry = feature['geometry'];
  final geomMap = geometry is Map<String, dynamic>
      ? geometry
      : const <String, dynamic>{};
  final coords = geomMap['coordinates'];
  if (coords is List && coords.length >= 2) {
    final lonRaw = coords[0];
    final latRaw = coords[1];
    if (lonRaw is num && latRaw is num) {
      final lon = lonRaw.toDouble();
      final lat = latRaw.toDouble();
      if (lon.isFinite && lat.isFinite) {
        return (lon: lon, lat: lat);
      }
    }
  }
  return (lon: double.nan, lat: double.nan);
}

List<T> _featuresFromGeoJson<T>(
  Map<String, dynamic> json,
  T Function(Map<String, dynamic> feature) map,
) {
  final features = json['features'];
  if (features is! List) return const [];
  return [
    for (final item in features)
      if (item is Map<String, dynamic>) map(item),
  ];
}

({
  String title,
  String severity,
  String description,
  int? expires,
  String? uri,
  List<String> regions,
})
_alertProps(Map<String, dynamic> feature) {
  final propsMap = _propsMap(feature);
  final expires = propsMap['expires'];
  final regionsRaw = propsMap['regions'];
  final regions = <String>[
    if (regionsRaw is List)
      for (final item in regionsRaw)
        if (item is String && item.trim().isNotEmpty) item.trim(),
    if (regionsRaw is String && regionsRaw.trim().isNotEmpty) regionsRaw.trim(),
  ];
  final title = propsMap['title'];
  final severity = propsMap['severity'];
  final description = propsMap['description'];
  final uri = propsMap['uri'];
  return (
    title: title is String ? title : '',
    severity: severity is String ? severity : '',
    description: description is String ? description : '',
    expires: expires is num ? expires.toInt() : null,
    uri: uri is String ? uri : null,
    regions: regions,
  );
}

List<List<List<double>>> _ringsFromGeoJsonFeature(
  Map<String, dynamic> feature,
) {
  final geometry = feature['geometry'];
  final geomMap = geometry is Map<String, dynamic>
      ? geometry
      : const <String, dynamic>{};
  final type = geomMap['type'] is String
      ? geomMap['type'] as String
      : 'Polygon';
  final coords = geomMap['coordinates'];
  if (coords is! List || coords.isEmpty) return const [];

  List<List<double>> parseRing(Object? raw) {
    if (raw is! List) return const [];
    final ring = <List<double>>[];
    for (final point in raw) {
      if (point is List && point.length >= 2) {
        final lon = point[0];
        final lat = point[1];
        if (lon is num && lat is num) {
          final lonValue = lon.toDouble();
          final latValue = lat.toDouble();
          if (lonValue.isFinite && latValue.isFinite) {
            ring.add([lonValue, latValue]);
          }
        }
      }
    }
    return ring;
  }

  if (type == 'MultiPolygon') {
    return [
      for (final polygon in coords)
        if (polygon is List && polygon.isNotEmpty) parseRing(polygon.first),
    ].where((r) => r.length >= 3).toList(growable: false);
  }
  final ring = parseRing(coords.first);
  return ring.length >= 3 ? [ring] : const [];
}

List<LibreWxrAlertFeature> radarAlertsFromFeature(
  Map<String, dynamic> feature,
) {
  final props = _alertProps(feature);
  final rings = _ringsFromGeoJsonFeature(feature);
  if (rings.isEmpty) return const [];
  return [
    for (final ring in rings)
      LibreWxrAlertFeature(
        title: props.title,
        severity: props.severity,
        description: props.description,
        expires: props.expires,
        uri: props.uri,
        regions: props.regions,
        ring: ring,
      ),
  ];
}

/// Parses alert GeoJSON, skipping malformed features.
List<LibreWxrAlertFeature> radarAlertsFromGeoJson(Map<String, dynamic> json) {
  final features = json['features'];
  if (features is! List) return const [];
  return [
    for (final item in features)
      if (item is Map<String, dynamic>) ...radarAlertsFromFeature(item),
  ].where((a) => a.ring.length >= 3).toList(growable: false);
}

LibreWxrLightningStrike radarLightningFromFeature(
  Map<String, dynamic> feature,
) {
  final propsMap = _propsMap(feature);
  final point = _pointLonLat(feature);
  final energy = propsMap['energy'];
  final satellite = propsMap['satellite'];
  return LibreWxrLightningStrike(
    lon: point.lon,
    lat: point.lat,
    energy: energy is num ? energy.toDouble() : null,
    satellite: satellite is String ? satellite : null,
  );
}

List<LibreWxrLightningStrike> radarLightningFromGeoJson(
  Map<String, dynamic> json,
) => [
  for (final strike in _featuresFromGeoJson(json, radarLightningFromFeature))
    if (strike.lon.isFinite && strike.lat.isFinite) strike,
];

LibreWxrStormCell radarStormCellFromFeature(Map<String, dynamic> feature) {
  final propsMap = _propsMap(feature);
  final point = _pointLonLat(feature);
  final maxDbz = propsMap['max_dbz'];
  final speed = propsMap['motion_speed_kmh'];
  final region = propsMap['region'];
  return LibreWxrStormCell(
    lon: point.lon,
    lat: point.lat,
    maxDbz: maxDbz is num ? maxDbz.toDouble() : null,
    motionSpeedKmh: speed is num ? speed.toDouble() : null,
    region: region is String ? region : null,
  );
}

List<LibreWxrStormCell> radarStormCellsFromGeoJson(Map<String, dynamic> json) =>
    [
      for (final cell in _featuresFromGeoJson(json, radarStormCellFromFeature))
        if (cell.lon.isFinite && cell.lat.isFinite) cell,
    ];
