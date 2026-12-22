import '../../helpers/fixtures.dart';

import '../../helpers/isar_test_helper.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:rain/data/repositories/cities_repository.dart';
import 'package:rain/domain/repositories/cities_repository.dart';

void main() {
  late TestIsarContext ctx;
  late CitiesRepository repository;

  setUp(() async {
    ctx = await openTestIsar();
    final remote = createFakeWeatherRemoteDatasource();
    repository = IsarCitiesRepository(ctx.isar, remote);
  });

  tearDown(() async {});

  group('CitiesRepository', () {
    test('addCard assigns sequential index', () async {
      final card = completeSavedPlace(index: null);
      await repository.addCard(card);

      final cards = await repository.getAllSorted();
      expect(cards, hasLength(1));
      expect(cards.first.index, 0);
    });

    test('getExpiredSorted returns stale cards only', () async {
      await repository.addCard(
        completeSavedPlace(timestamp: DateTime(2026, 6, 4)),
      );
      await repository.addCard(
        completeSavedPlace(id: 2, timestamp: DateTime(2026, 6, 6), index: 1),
      );

      final expired = await repository.getExpiredSorted(DateTime(2026, 6, 5));
      expect(expired, hasLength(1));
    });

    test('fetchCard returns card from remote datasource', () async {
      final card = await repository.fetchCard(
        55.75,
        37.62,
        'Moscow',
        'Moscow Oblast',
      );

      expect(card.city, 'Moscow');
      expect(card.temperature2M, isNotEmpty);
    });

    test('deleteCard removes card from storage', () async {
      final card = completeSavedPlace();
      await repository.addCard(card);
      final stored = (await repository.getAllSorted()).first;

      await repository.deleteCard(stored);

      expect(await repository.getAllSorted(), isEmpty);
    });

    test('repairIndices fixes gaps on read', () async {
      await seedSavedPlace(ctx.isar, completeSavedPlace(index: 0));
      await seedSavedPlace(ctx.isar, completeSavedPlace(id: 2, index: 3));

      final cards = await repository.getAllSorted();
      expect(cards.map((c) => c.index).toList(), [0, 1]);
    });

    test('reorder moves card and reindexes', () async {
      await repository.addCard(completeSavedPlace(id: 1, index: 0));
      await repository.addCard(
        completeSavedPlace(
          id: 2,
          index: 1,
        ).copyWith(city: 'Berlin', district: 'Berlin'),
      );

      await repository.reorder(0, 1);

      final cards = await repository.getAllSorted();
      expect(cards.first.city, 'Berlin');
      expect(cards.map((c) => c.index).toList(), [0, 1]);
    });

    test('reorder uses the final index reported by the list', () async {
      await repository.addCard(completeSavedPlace(id: 1, index: 0));
      await repository.addCard(
        completeSavedPlace(
          id: 2,
          index: 1,
        ).copyWith(city: 'Berlin', district: 'Berlin'),
      );
      await repository.addCard(
        completeSavedPlace(
          id: 3,
          index: 2,
        ).copyWith(city: 'Paris', district: 'Paris'),
      );

      await repository.reorder(0, 2);

      final cards = await repository.getAllSorted();
      expect(cards.map((c) => c.city).toList(), ['Berlin', 'Paris', 'Moscow']);
      expect(cards.map((c) => c.index).toList(), [0, 1, 2]);
    });

    test('upsertAtFront inserts new card at index 0', () async {
      await repository.addCard(completeSavedPlace(id: 1, index: 0));

      await repository.upsertAtFront(
        completeSavedPlace(
          id: 2,
          index: 1,
        ).copyWith(city: 'Berlin', district: 'Berlin', lat: 52.52, lon: 13.41),
      );

      final cards = await repository.getAllSorted();
      expect(cards, hasLength(2));
      expect(cards.first.city, 'Berlin');
      expect(cards.map((c) => c.index).toList(), [0, 1]);
    });

    test('upsertAtFront moves existing card to front', () async {
      await repository.addCard(completeSavedPlace(id: 1, index: 0));
      await repository.addCard(
        completeSavedPlace(
          id: 2,
          index: 1,
        ).copyWith(city: 'Berlin', district: 'Berlin'),
      );
      final berlin = (await repository.getAllSorted()).last;

      await repository.upsertAtFront(berlin.copyWith(city: 'Berlin Updated'));

      final cards = await repository.getAllSorted();
      expect(cards, hasLength(2));
      expect(cards.first.city, 'Berlin Updated');
      expect(cards.first.id, berlin.id);
      expect(cards.map((c) => c.index).toList(), [0, 1]);
    });

    test('updateCard persists field changes', () async {
      final card = completeSavedPlace();
      await repository.addCard(card);
      final stored = (await repository.getAllSorted()).first;

      await repository.updateCard(stored.copyWith(city: 'Berlin'));

      final updated = (await repository.getAllSorted()).first;
      expect(updated.city, 'Berlin');
    });

    test(
      'applyRemoteUpdate copies forecast fields onto existing card',
      () async {
        final card = completeSavedPlace();
        await repository.addCard(card);
        final stored = (await repository.getAllSorted()).first;
        final remote = await repository.fetchCard(
          55.75,
          37.62,
          'Moscow',
          'Moscow Oblast',
        );

        final merged = await repository.applyRemoteUpdate(stored, remote);

        expect(merged.city, 'Moscow');
        expect(merged.id, stored.id);
      },
    );
  });
}
