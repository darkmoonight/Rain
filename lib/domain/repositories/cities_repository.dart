import 'package:rain/domain/entities/saved_place.dart';

abstract class CitiesRepository {
  Future<List<SavedPlace>> getAllSorted();

  Future<SavedPlace?> getById(int id);

  Future<void> repairIndices();

  Future<List<SavedPlace>> getExpiredSorted(DateTime expiry);

  Future<SavedPlace> fetchCard(
    double lat,
    double lon,
    String city,
    String district,
  );

  Future<SavedPlace> addCard(SavedPlace place);

  /// Updates and moves an existing id to the front; otherwise inserts a new card.
  Future<SavedPlace> upsertAtFront(SavedPlace place);

  Future<SavedPlace> updateCard(SavedPlace place);

  Future<void> deleteCard(SavedPlace place);

  Future<SavedPlace> applyRemoteUpdate(SavedPlace oldPlace, SavedPlace updated);

  Future<void> reorder(int oldIndex, int newIndex);
}
