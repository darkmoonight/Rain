import 'package:rain/domain/entities/saved_place.dart';

class WeatherCardValidator {
  const WeatherCardValidator._();

  static bool isComplete(SavedPlace card) =>
      card.isTileReady && card.hasConsistentHourly && card.hasConsistentDaily;

  static bool isExpired(SavedPlace card, DateTime expiry) =>
      card.timestamp == null || card.timestamp!.isBefore(expiry);

  static List<SavedPlace> filterComplete(Iterable<SavedPlace> cards) =>
      cards.where(isComplete).toList();

  static List<SavedPlace> filterExpired(
    Iterable<SavedPlace> cards,
    DateTime expiry,
  ) => cards.where((card) => isExpired(card, expiry)).toList();

  /// [query] must already be lowercased.
  static bool matchesSearch(SavedPlace card, String query) {
    if (query.isEmpty) return true;
    final city = card.city?.toLowerCase() ?? '';
    final district = card.district?.toLowerCase() ?? '';
    return city.contains(query) || district.contains(query);
  }

  static SavedPlace? findById(List<SavedPlace> cards, int id) {
    for (final card in cards) {
      if (card.id == id) return card;
    }
    return null;
  }

  static bool needsIndexRepair(List<SavedPlace> cards) =>
      cards.asMap().entries.any((e) => e.value.index != e.key);

  static List<SavedPlace> applyRepairedIndices(List<SavedPlace> cards) => [
    for (var i = 0; i < cards.length; i++) cards[i].copyWith(index: i),
  ];
}
