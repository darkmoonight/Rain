import 'package:isar_community/isar.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/geo_place.dart';
import 'package:rain/domain/repositories/location_cache_repository.dart';

/// Isar implementation of [LocationCacheRepository].
class IsarLocationCacheRepository implements LocationCacheRepository {
  IsarLocationCacheRepository(this._isar);

  final Isar _isar;

  @override
  Future<GeoPlace> read() async {
    final location =
        await _isar.locationCaches.where().findFirst() ?? LocationCache();
    return DomainMapper.placeToDomain(location);
  }

  @override
  Future<void> save(GeoPlace place) async {
    final existing = _isar.locationCaches.where().findFirstSync();
    final isar = DomainMapper.placeToIsar(place, existing: existing);
    _isar.writeTxnSync(() => _isar.locationCaches.putSync(isar));
  }
}
