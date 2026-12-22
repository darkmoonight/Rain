import 'package:rain/domain/entities/geo_place.dart';

abstract class LocationCacheRepository {
  Future<GeoPlace> read();

  Future<void> save(GeoPlace place);
}
