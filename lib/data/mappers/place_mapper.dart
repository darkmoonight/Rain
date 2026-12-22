import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/geo_place.dart';

GeoPlace placeToDomain(LocationCache c) =>
    GeoPlace(lat: c.lat, lon: c.lon, city: c.city, district: c.district);

LocationCache placeToIsar(GeoPlace e, {LocationCache? existing}) {
  final c = existing ?? LocationCache();
  c.lat = e.lat;
  c.lon = e.lon;
  c.city = e.city;
  c.district = e.district;
  return c;
}

void applyPlaceToIsar(GeoPlace e, LocationCache c) {
  c.lat = e.lat;
  c.lon = e.lon;
  c.city = e.city;
  c.district = e.district;
}
