/// Helpers for comparing geographic coordinates with a small tolerance.
class GeoCoordinates {
  GeoCoordinates._();

  /// Decimal places for equality (~11 m). Absorbs GPS / geocoder float noise.
  static const int precision = 4;

  /// True when both pairs are non-null and match at [precision] decimal places.
  static bool same(double? aLat, double? aLon, double? bLat, double? bLon) {
    if (aLat == null || aLon == null || bLat == null || bLon == null) {
      return false;
    }
    return _round(aLat) == _round(bLat) && _round(aLon) == _round(bLon);
  }

  static double _round(double value) =>
      double.parse(value.toStringAsFixed(precision));
}
