/// Root response from the Open-Meteo geocoding search endpoint.
class CityApi {
  CityApi({required this.results});

  List<Result> results;

  /// Deserializes a [CityApi] from a JSON map, skipping malformed matches.
  factory CityApi.fromJson(Map<String, dynamic> json) {
    final raw = json['results'];
    if (raw is! List) return CityApi(results: List<Result>.empty());
    return CityApi(
      results: [
        for (final item in raw)
          if (item is Map<String, dynamic>) ?Result.tryFromJson(item),
      ],
    );
  }
}

/// A single city match within a geocoding search response.
class Result {
  Result({
    required this.admin1,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  String admin1;
  String name;
  double latitude;
  double longitude;

  /// Deserializes a [Result], or null when name/coordinates are unusable.
  static Result? tryFromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    if (name is! String || name.isEmpty) return null;
    if (latitude is! num || longitude is! num) return null;
    final lat = latitude.toDouble();
    final lon = longitude.toDouble();
    if (!lat.isFinite || !lon.isFinite) return null;
    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) return null;
    final admin1 = json['admin1'];
    return Result(
      admin1: admin1 is String ? admin1 : '',
      name: name,
      latitude: lat,
      longitude: lon,
    );
  }

  /// Deserializes a [Result] from a JSON map. Throws when the match is invalid.
  factory Result.fromJson(Map<String, dynamic> json) {
    final parsed = tryFromJson(json);
    if (parsed == null) {
      throw const FormatException('Invalid geocoding result');
    }
    return parsed;
  }
}
