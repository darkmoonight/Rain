import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/geo_place.dart';

/// Maps a persisted location cache row to a domain place.
GeoPlace placeToDomain(LocationCache c) =>
    GeoPlace(lat: c.lat, lon: c.lon, city: c.city, district: c.district);

/// Builds an Isar location cache row from a domain place.
LocationCache placeToIsar(GeoPlace e, {LocationCache? existing}) {
  final c = existing ?? LocationCache();
  c.lat = e.lat;
  c.lon = e.lon;
  c.city = e.city;
  c.district = e.district;
  return c;
}

/// Copies a domain place onto an existing Isar location cache row.
void applyPlaceToIsar(GeoPlace e, LocationCache c) {
  c.lat = e.lat;
  c.lon = e.lon;
  c.city = e.city;
  c.district = e.district;
}
