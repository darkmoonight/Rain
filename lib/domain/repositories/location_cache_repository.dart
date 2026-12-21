import 'package:rain/domain/entities/geo_place.dart';

/// Port for the primary location cache.
abstract class LocationCacheRepository {
  Future<GeoPlace> read();

  Future<void> save(GeoPlace place);
}
