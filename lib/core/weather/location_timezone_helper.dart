import 'package:lat_lng_to_timezone/lat_lng_to_timezone.dart' as tzmap;
import 'package:rain/domain/entities/entities.dart';

class LocationTimezoneHelper {
  static String? fromCoordinates(double? lat, double? lon) {
    if (lat == null || lon == null) return null;
    return tzmap.latLngToTimezoneString(lat, lon);
  }

  /// Geographic lookup from [lat]/[lon] wins over a mismatched [cached] timezone.
  static String resolve({
    String? cached,
    required double? lat,
    required double? lon,
  }) {
    final fromCoords = fromCoordinates(lat, lon);
    if (cached == null || cached.isEmpty) {
      return fromCoords ?? 'UTC';
    }
    if (fromCoords != null && cached != fromCoords) {
      return fromCoords;
    }
    return cached;
  }

  static String forSavedPlace(SavedPlace card) =>
      resolve(cached: card.timezone, lat: card.lat, lon: card.lon);

  /// Returns null when the stored timezone already matches.
  static SavedPlace? repairCardTimezone(SavedPlace card) {
    final timezone = forSavedPlace(card);
    if (card.timezone == timezone) return null;
    return card.copyWith(timezone: timezone);
  }
}
