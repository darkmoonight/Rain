class GeoCoordinates {
  GeoCoordinates._();

  /// Equality uses four decimal places (~11 m) to absorb GPS float noise.
  static const int precision = 4;

  /// Forecast requests round to two decimal places (~1 km).
  static const int forecastPrecision = 2;

  static double forForecast(double value) =>
      double.parse(value.toStringAsFixed(forecastPrecision));

  static bool isValid(double? lat, double? lon) {
    if (lat == null || lon == null) return false;
    if (!lat.isFinite || !lon.isFinite) return false;
    return lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
  }

  static bool same(double? aLat, double? aLon, double? bLat, double? bLon) {
    if (aLat == null || aLon == null || bLat == null || bLon == null) {
      return false;
    }
    return _round(aLat) == _round(bLat) && _round(aLon) == _round(bLon);
  }

  static double _round(double value) =>
      double.parse(value.toStringAsFixed(precision));
}
