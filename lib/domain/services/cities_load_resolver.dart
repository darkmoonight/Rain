import 'package:rain/domain/entities/saved_place.dart';

class CitiesLoadResult {
  const CitiesLoadResult({required this.cards});

  final List<SavedPlace> cards;
}

class CitiesLoadResolver {
  const CitiesLoadResolver._();

  static CitiesLoadResult resolve({required List<SavedPlace> fromDb}) =>
      CitiesLoadResult(cards: fromDb);
}
