/// One radar/nowcast or satellite frame from LibreWXR weather-maps metadata.
class LibreWxrRadarFrame {
  const LibreWxrRadarFrame({
    required this.time,
    required this.path,
    this.isNowcast = false,
  });

  final int time;

  /// Tile path prefix, e.g. `/v2/radar/1773030600`.
  final String path;
  final bool isNowcast;
}

/// Named radar color palette from weather-maps metadata.
class LibreWxrColorScheme {
  const LibreWxrColorScheme({required this.id, required this.name});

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

  final String host;
  final List<LibreWxrRadarFrame> past;
  final List<LibreWxrRadarFrame> nowcast;
  final List<LibreWxrColorScheme> colorSchemes;
  final List<LibreWxrRadarFrame> satelliteInfrared;

  List<LibreWxrRadarFrame> get timeline => [...past, ...nowcast];

  int get defaultFrameIndex {
    if (past.isEmpty) {
      return timeline.isEmpty ? 0 : timeline.length - 1;
    }
    return past.length - 1;
  }
}

/// Live catalog update from the LibreWXR websocket or a refresh.
class RadarMapsUpdate {
  const RadarMapsUpdate(this.maps);

  final LibreWxrWeatherMaps maps;
}

/// Viewport bbox for radar overlay GeoJSON queries.
typedef RadarBbox = ({double west, double south, double east, double north});

/// Thrown when a radar overlay request is superseded or the map leaves.
class RadarRequestCancelled implements Exception {
  const RadarRequestCancelled();
}

/// Cancellation handle owned by [RadarRepository] callers.
class RadarCancelToken {
  bool _cancelled = false;
  String? reason;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _cancelled;

  void cancel([String? reason]) {
    if (_cancelled) return;
    _cancelled = true;
    this.reason = reason;
    for (final listener in List<void Function()>.of(_listeners)) {
      listener();
    }
    _listeners.clear();
  }

  void onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
      return;
    }
    _listeners.add(listener);
  }
}

enum LibreWxrAlertStatus { expected, active, expired }

/// One WMO CAP / NWS alert polygon from LibreWXR `/v2/alerts`.
class LibreWxrAlertFeature {
  LibreWxrAlertFeature({
    required this.title,
    required this.severity,
    required this.description,
    required this.ring,
    this.expires,
    this.uri,
    this.regions = const [],
  });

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

  bool get hasOpenableUri {
    final value = uri?.trim() ?? '';
    final parsed = Uri.tryParse(value);
    return parsed != null && parsed.scheme == 'https' && parsed.host.isNotEmpty;
  }

  LibreWxrAlertStatus statusAt([DateTime? now]) {
    final expiresAt = expires;
    if (expiresAt == null) return LibreWxrAlertStatus.expected;
    final instant = now ?? DateTime.now().toUtc();
    final expiry = DateTime.fromMillisecondsSinceEpoch(
      expiresAt * 1000,
      isUtc: true,
    );
    if (instant.isAfter(expiry)) return LibreWxrAlertStatus.expired;
    if (title.toLowerCase().contains('until') ||
        shortTitle.toLowerCase().contains('advisory') ||
        shortTitle.toLowerCase().contains('watch')) {
      return LibreWxrAlertStatus.expected;
    }
    return LibreWxrAlertStatus.active;
  }

  /// Hazard chips from title/description keywords (not region lists).
  List<String> get hazardTags {
    final haystack = '$title\n$description'.toLowerCase();
    const catalog = <(String, List<String>)>[
      ('marine', ['marine', 'small craft', 'seas ', 'coastal waters', 'surf']),
      ('flood', ['flood', 'flash flood']),
      ('thunderstorm', ['thunderstorm', 'severe thunderstorm', 'tornado']),
      (
        'winter',
        ['winter', 'blizzard', 'ice storm', 'icing', 'snow', 'freezing'],
      ),
      ('wind', ['high wind', 'wind advisory', 'gale']),
      ('fire', ['red flag', 'fire weather', 'wildfire']),
      ('heat', ['heat', 'excessive heat']),
      ('fog', ['fog', 'dense fog']),
      ('air_quality', ['air quality', 'smoke']),
    ];
    return [
      for (final entry in catalog)
        if (entry.$2.any(haystack.contains)) entry.$1,
    ];
  }
}

/// One GOES GLM / MTG LI strike from LibreWXR `/v2/lightning`.
class LibreWxrLightningStrike {
  const LibreWxrLightningStrike({
    required this.lon,
    required this.lat,
    this.energy,
    this.satellite,
  });

  final double lon;
  final double lat;
  final double? energy;
  final String? satellite;
}

/// One convective cell centroid from LibreWXR `/v2/storm-cells`.
class LibreWxrStormCell {
  const LibreWxrStormCell({
    required this.lon,
    required this.lat,
    this.maxDbz,
    this.motionSpeedKmh,
    this.region,
  });

  final double lon;
  final double lat;
  final double? maxDbz;
  final double? motionSpeedKmh;
  final String? region;
}
