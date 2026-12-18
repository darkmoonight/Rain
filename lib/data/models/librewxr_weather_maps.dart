/// One radar/nowcast or satellite frame from LibreWXR weather-maps metadata.
class LibreWxrRadarFrame {
  const LibreWxrRadarFrame({
    required this.time,
    required this.path,
    this.isNowcast = false,
  });

  factory LibreWxrRadarFrame.fromJson(
    Map<String, dynamic> json, {
    bool isNowcast = false,
  }) => LibreWxrRadarFrame(
    time: (json['time'] as num).toInt(),
    path: json['path'] as String,
    isNowcast: isNowcast,
  );

  /// Unix timestamp of the frame.
  final int time;

  /// Tile path prefix, e.g. `/v2/radar/1773030600`.
  final String path;

  /// True when the frame comes from `radar.nowcast`.
  final bool isNowcast;
}

/// Named radar color palette from weather-maps metadata.
class LibreWxrColorScheme {
  const LibreWxrColorScheme({required this.id, required this.name});

  factory LibreWxrColorScheme.fromJson(Map<String, dynamic> json) =>
      LibreWxrColorScheme(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? 'Palette ${json['id']}',
      );

  final int id;
  final String name;
}

/// Parsed LibreWXR `/public/weather-maps.json` payload.
class LibreWxrWeatherMaps {
  const LibreWxrWeatherMaps({
    required this.host,
    required this.past,
    required this.nowcast,
    this.colorSchemes = const [],
    this.satelliteInfrared = const [],
  });

  factory LibreWxrWeatherMaps.fromJson(Map<String, dynamic> json) {
    final radar = json['radar'];
    final radarMap = radar is Map<String, dynamic> ? radar : const {};
    List<LibreWxrRadarFrame> frames(String key, {required bool isNowcast}) {
      final raw = radarMap[key];
      if (raw is! List) return const [];
      return [
        for (final item in raw)
          if (item is Map<String, dynamic>)
            LibreWxrRadarFrame.fromJson(item, isNowcast: isNowcast),
      ];
    }

    final schemesRaw = radarMap['colorSchemes'];
    final colorSchemes = <LibreWxrColorScheme>[
      if (schemesRaw is List)
        for (final item in schemesRaw)
          if (item is Map<String, dynamic>) LibreWxrColorScheme.fromJson(item),
    ];

    final satellite = json['satellite'];
    final satelliteMap = satellite is Map<String, dynamic>
        ? satellite
        : const <String, dynamic>{};
    final infraredRaw = satelliteMap['infrared'];
    final satelliteInfrared = <LibreWxrRadarFrame>[
      if (infraredRaw is List)
        for (final item in infraredRaw)
          if (item is Map<String, dynamic>) LibreWxrRadarFrame.fromJson(item),
    ];

    return LibreWxrWeatherMaps(
      host: (json['host'] as String).replaceAll(RegExp(r'/$'), ''),
      past: frames('past', isNowcast: false),
      nowcast: frames('nowcast', isNowcast: true),
      colorSchemes: colorSchemes,
      satelliteInfrared: satelliteInfrared,
    );
  }

  final String host;
  final List<LibreWxrRadarFrame> past;
  final List<LibreWxrRadarFrame> nowcast;
  final List<LibreWxrColorScheme> colorSchemes;
  final List<LibreWxrRadarFrame> satelliteInfrared;

  /// Past frames followed by nowcast for the scrubber timeline.
  List<LibreWxrRadarFrame> get timeline => [...past, ...nowcast];

  /// Index of the latest past frame in [timeline], or last frame if past is empty.
  int get defaultFrameIndex {
    if (past.isEmpty) {
      return timeline.isEmpty ? 0 : timeline.length - 1;
    }
    return past.length - 1;
  }
}

/// One WMO CAP / NWS alert polygon from LibreWXR `/v2/alerts`.
class LibreWxrAlertFeature {
  const LibreWxrAlertFeature({
    required this.title,
    required this.severity,
    required this.description,
    required this.ring,
    this.expires,
    this.uri,
    this.regions = const [],
  });

  factory LibreWxrAlertFeature.fromGeoJson(Map<String, dynamic> feature) {
    final rings = ringsFromGeoJsonFeature(feature);
    final props = _propsFromFeature(feature);
    return LibreWxrAlertFeature(
      title: props.title,
      severity: props.severity,
      description: props.description,
      expires: props.expires,
      uri: props.uri,
      regions: props.regions,
      ring: rings.isEmpty ? const [] : rings.first,
    );
  }

  /// Expands Polygon / MultiPolygon features into one alert per outer ring.
  static List<LibreWxrAlertFeature> manyFromGeoJsonFeature(
    Map<String, dynamic> feature,
  ) {
    final props = _propsFromFeature(feature);
    final rings = ringsFromGeoJsonFeature(feature);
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

  static ({
    String title,
    String severity,
    String description,
    int? expires,
    String? uri,
    List<String> regions,
  })
  _propsFromFeature(Map<String, dynamic> feature) {
    final props = feature['properties'];
    final propsMap = props is Map<String, dynamic>
        ? props
        : const <String, dynamic>{};
    final expires = propsMap['expires'];
    final regionsRaw = propsMap['regions'];
    final regions = <String>[
      if (regionsRaw is List)
        for (final item in regionsRaw)
          if (item is String && item.trim().isNotEmpty) item.trim(),
      if (regionsRaw is String && regionsRaw.trim().isNotEmpty)
        regionsRaw.trim(),
    ];
    return (
      title: propsMap['title'] as String? ?? '',
      severity: propsMap['severity'] as String? ?? '',
      description: propsMap['description'] as String? ?? '',
      expires: expires is num ? expires.toInt() : null,
      uri: propsMap['uri'] as String?,
      regions: regions,
    );
  }

  /// Outer rings as `[lon, lat]` pairs from Polygon or MultiPolygon geometry.
  static List<List<List<double>>> ringsFromGeoJsonFeature(
    Map<String, dynamic> feature,
  ) {
    final geometry = feature['geometry'];
    final geomMap = geometry is Map<String, dynamic>
        ? geometry
        : const <String, dynamic>{};
    final type = geomMap['type'] as String? ?? 'Polygon';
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
            ring.add([lon.toDouble(), lat.toDouble()]);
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
    // Polygon (or legacy shape): first ring is exterior.
    final ring = parseRing(coords.first);
    return ring.length >= 3 ? [ring] : const [];
  }

  final String title;
  final String severity;
  final String description;
  final int? expires;
  final String? uri;
  final List<String> regions;

  /// Outer ring as `[lon, lat]` pairs.
  final List<List<double>> ring;

  /// Event name before NWS-style " issued …" suffix, else [title].
  String get shortTitle {
    final match = RegExp(
      r'^(.+?)\s+issued\b',
      caseSensitive: false,
    ).firstMatch(title);
    final name = match?.group(1)?.trim();
    if (name != null && name.isNotEmpty) return name;
    return title.isEmpty ? '' : title;
  }

  /// True when [uri] can be opened in a browser.
  bool get hasOpenableUri {
    final value = uri?.trim() ?? '';
    return value.startsWith('http://') || value.startsWith('https://');
  }

  /// Lifecycle chip relative to [now] (defaults to current UTC time).
  LibreWxrAlertStatus statusAt([DateTime? now]) {
    final expiresAt = expires;
    if (expiresAt == null) return LibreWxrAlertStatus.expected;
    final instant = now ?? DateTime.now().toUtc();
    final expiry = DateTime.fromMillisecondsSinceEpoch(
      expiresAt * 1000,
      isUtc: true,
    );
    if (instant.isAfter(expiry)) return LibreWxrAlertStatus.expired;
    // Still valid but title uses "until"/"issued" future window → expected.
    if (title.toLowerCase().contains('until') ||
        shortTitle.toLowerCase().contains('advisory') ||
        shortTitle.toLowerCase().contains('watch')) {
      return LibreWxrAlertStatus.expected;
    }
    return LibreWxrAlertStatus.active;
  }

  /// Short hazard labels inferred from title/description (not region dump).
  List<String> get hazardTags {
    final haystack = '$title\n$description'.toLowerCase();
    const catalog = <(String, List<String>)>[
      ('Marine', ['marine', 'small craft', 'seas ', 'coastal waters', 'surf']),
      ('Flood', ['flood', 'flash flood']),
      ('Thunderstorm', ['thunderstorm', 'severe thunderstorm', 'tornado']),
      ('Winter', [
        'winter',
        'blizzard',
        'ice storm',
        'icing',
        'snow',
        'freezing',
      ]),
      ('Wind', ['high wind', 'wind advisory', 'gale']),
      ('Fire', ['red flag', 'fire weather', 'wildfire']),
      ('Heat', ['heat', 'excessive heat']),
      ('Fog', ['fog', 'dense fog']),
      ('Air quality', ['air quality', 'smoke']),
    ];
    final tags = <String>[
      for (final entry in catalog)
        if (entry.$2.any(haystack.contains)) entry.$1,
    ];
    return tags;
  }

  static List<LibreWxrAlertFeature> listFromGeoJson(Map<String, dynamic> json) {
    final features = json['features'];
    if (features is! List) return const [];
    return [
      for (final item in features)
        if (item is Map<String, dynamic>)
          ...LibreWxrAlertFeature.manyFromGeoJsonFeature(item),
    ].where((a) => a.ring.length >= 3).toList(growable: false);
  }
}

/// Compact status chip for alert cards.
enum LibreWxrAlertStatus { expected, active, expired }

/// One GOES GLM / MTG LI strike from LibreWXR `/v2/lightning`.
class LibreWxrLightningStrike {
  const LibreWxrLightningStrike({
    required this.lon,
    required this.lat,
    this.utc,
    this.energy,
    this.satellite,
  });

  factory LibreWxrLightningStrike.fromGeoJson(Map<String, dynamic> feature) {
    final props = feature['properties'];
    final propsMap = props is Map<String, dynamic>
        ? props
        : const <String, dynamic>{};
    final geometry = feature['geometry'];
    final geomMap = geometry is Map<String, dynamic>
        ? geometry
        : const <String, dynamic>{};
    final coords = geomMap['coordinates'];
    double lon = 0;
    double lat = 0;
    if (coords is List && coords.length >= 2) {
      final lonRaw = coords[0];
      final latRaw = coords[1];
      if (lonRaw is num && latRaw is num) {
        lon = lonRaw.toDouble();
        lat = latRaw.toDouble();
      }
    }
    final utc = propsMap['utc'];
    final energy = propsMap['energy'];
    return LibreWxrLightningStrike(
      lon: lon,
      lat: lat,
      utc: utc is num ? utc.toInt() : null,
      energy: energy is num ? energy.toDouble() : null,
      satellite: propsMap['satellite'] as String?,
    );
  }

  final double lon;
  final double lat;
  final int? utc;
  final double? energy;
  final String? satellite;

  static List<LibreWxrLightningStrike> listFromGeoJson(
    Map<String, dynamic> json,
  ) {
    final features = json['features'];
    if (features is! List) return const [];
    return [
      for (final item in features)
        if (item is Map<String, dynamic>)
          LibreWxrLightningStrike.fromGeoJson(item),
    ];
  }
}

/// One convective cell centroid from LibreWXR `/v2/storm-cells`.
class LibreWxrStormCell {
  const LibreWxrStormCell({
    required this.lon,
    required this.lat,
    this.areaKm2,
    this.maxDbz,
    this.motionSpeedKmh,
    this.motionHeadingDeg,
    this.region,
  });

  factory LibreWxrStormCell.fromGeoJson(Map<String, dynamic> feature) {
    final props = feature['properties'];
    final propsMap = props is Map<String, dynamic>
        ? props
        : const <String, dynamic>{};
    final geometry = feature['geometry'];
    final geomMap = geometry is Map<String, dynamic>
        ? geometry
        : const <String, dynamic>{};
    final coords = geomMap['coordinates'];
    double lon = 0;
    double lat = 0;
    if (coords is List && coords.length >= 2) {
      final lonRaw = coords[0];
      final latRaw = coords[1];
      if (lonRaw is num && latRaw is num) {
        lon = lonRaw.toDouble();
        lat = latRaw.toDouble();
      }
    }
    final area = propsMap['area_km2'];
    final maxDbz = propsMap['max_dbz'];
    final speed = propsMap['motion_speed_kmh'];
    final heading = propsMap['motion_heading_deg'];
    return LibreWxrStormCell(
      lon: lon,
      lat: lat,
      areaKm2: area is num ? area.toDouble() : null,
      maxDbz: maxDbz is num ? maxDbz.toDouble() : null,
      motionSpeedKmh: speed is num ? speed.toDouble() : null,
      motionHeadingDeg: heading is num ? heading.toDouble() : null,
      region: propsMap['region'] as String?,
    );
  }

  final double lon;
  final double lat;
  final double? areaKm2;
  final double? maxDbz;
  final double? motionSpeedKmh;
  final double? motionHeadingDeg;
  final String? region;

  static List<LibreWxrStormCell> listFromGeoJson(Map<String, dynamic> json) {
    final features = json['features'];
    if (features is! List) return const [];
    return [
      for (final item in features)
        if (item is Map<String, dynamic>) LibreWxrStormCell.fromGeoJson(item),
    ];
  }
}
