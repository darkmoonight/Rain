import '../../../helpers/fake_services.dart';
import '../../../helpers/fixtures.dart';
import '../../../helpers/isar_test_helper.dart';
import '../../../helpers/test_bootstrap.dart';
import '../../../helpers/throwing_cities_repository.dart';
import '../../../helpers/widget_test_harness.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/repositories/cities_repository.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';

void main() {
  group('CitiesNotifier', () {
    late TestBootstrapContext ctx;

    setUp(() async {
      ctx = await createTestBootstrap();
      setTestConnectivity(true);
    });

    tearDown(() async {
      await ctx.dispose();
    });

    ProviderContainer createContainer({List overrides = const []}) {
      final container = createTestContainer(
        bootstrap: ctx.bootstrap,
        overrides: [
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
          ...overrides,
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('refresh shows cached cards while stale network update runs', () async {
      final card = completeSavedPlace(
        timestamp: DateTime.now().subtract(const Duration(hours: 24)),
      );
      await seedSavedPlace(ctx.isarContext.isar, card);

      final gate = Completer<void>();
      final delayedRepo = _DelayedCitiesRepository(
        ctx.isarContext.isar,
        createFakeWeatherRemoteDatasource(),
        gate,
      );

      final container = createContainer(
        overrides: [citiesRepositoryProvider.overrideWithValue(delayedRepo)],
      );

      final refreshFuture = container
          .read(citiesNotifierProvider.notifier)
          .refreshIfStale();

      // Wait until cache is visible and the stale network refresh has started.
      late CitiesState midState;
      for (var i = 0; i < 50; i++) {
        await Future<void>.delayed(Duration.zero);
        midState = container.read(citiesNotifierProvider);
        if (!midState.isLoading && midState.isRefreshing) break;
      }

      expect(midState.isLoading, isFalse);
      expect(midState.cards, hasLength(1));
      expect(midState.cards.first.city, 'Moscow');
      expect(midState.isRefreshing, isTrue);

      gate.complete();
      await refreshFuture;

      final finalState = container.read(citiesNotifierProvider);
      expect(finalState.isRefreshing, isFalse);
      expect(finalState.cards, hasLength(1));
    });

    test('refreshIfStale skips network when cache is still fresh', () async {
      await seedSavedPlace(ctx.isarContext.isar, completeSavedPlace());

      final container = createContainer();

      await container.read(citiesNotifierProvider.notifier).refreshIfStale();

      final state = container.read(citiesNotifierProvider);
      expect(state.isLoading, isFalse);
      expect(state.cards, hasLength(1));
      expect(state.isRefreshing, isFalse);
    });

    test('refreshIfStale emits no_inter when offline', () async {
      final card = completeSavedPlace(
        timestamp: DateTime.now().subtract(const Duration(hours: 24)),
      );
      await seedSavedPlace(ctx.isarContext.isar, card);
      setTestConnectivity(false);

      final container = createContainer();

      await container.read(citiesNotifierProvider.notifier).refreshIfStale();

      final state = container.read(citiesNotifierProvider);
      expect(state.isRefreshing, isFalse);
      expect(state.userMessage?.key, 'no_inter');
      expect(state.userMessage?.isError, isTrue);
    });

    test('refresh loads cards from database', () async {
      await seedSavedPlace(ctx.isarContext.isar, completeSavedPlace());

      final container = createContainer();

      await container.read(citiesNotifierProvider.notifier).refresh(all: false);

      final state = container.read(citiesNotifierProvider);
      expect(state.isLoading, isFalse);
      expect(state.cards, hasLength(1));
      expect(state.cards.first.city, 'Moscow');
    });

    test('deleteCard removes card from state', () async {
      final card = await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(),
      );

      final container = createContainer();

      await container.read(citiesNotifierProvider.notifier).deleteCard(card);

      final state = container.read(citiesNotifierProvider);
      expect(state.cards, isEmpty);
      expect(state.loadError, isFalse);
      expect(
        await container.read(citiesRepositoryProvider).getAllSorted(),
        isEmpty,
      );
    });

    test('deleteCard clears widgetPlaceId for that city', () async {
      final card = await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(),
      );
      final settings = DomainMapper.settingsToDomain(ctx.bootstrap.settings)
          .copyWith(widgetPlaceId: card.id);
      DomainMapper.applySettingsToIsar(settings, ctx.bootstrap.settings);
      await seedSettings(ctx.isarContext.isar, ctx.bootstrap.settings);

      final fakeHomeWidget = FakeHomeWidgetService();
      final container = createContainer(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
        ],
      );

      expect(container.read(settingsProvider).widgetPlaceId, card.id);

      await container.read(citiesNotifierProvider.notifier).deleteCard(card);

      expect(container.read(settingsProvider).widgetPlaceId, isNull);
      expect(fakeHomeWidget.updateCalls, greaterThan(0));
    });

    test(
      'refresh sets loadError when database read fails with cards',
      () async {
        final card = await seedSavedPlace(
          ctx.isarContext.isar,
          completeSavedPlace(),
        );

        final throwingRepo = ThrowingCitiesRepository(
          ctx.isarContext.isar,
          createFakeWeatherRemoteDatasource(),
        );

        final container = createContainer(
          overrides: [citiesRepositoryProvider.overrideWithValue(throwingRepo)],
        );

        await container
            .read(citiesNotifierProvider.notifier)
            .refresh(all: false);

        expect(card.id, isNotNull);

        throwingRepo.throwOnGetAllSorted = true;
        await container
            .read(citiesNotifierProvider.notifier)
            .refresh(all: false);

        final state = container.read(citiesNotifierProvider);
        expect(state.loadError, isTrue);
        expect(state.cards, hasLength(1));
        expect(state.cards.first.city, 'Moscow');
      },
    );

    test(
      'deleteCard keeps loadError false when reload fails on empty list',
      () async {
        final card = await seedSavedPlace(
          ctx.isarContext.isar,
          completeSavedPlace(),
        );

        final throwingRepo = ThrowingCitiesRepository(
          ctx.isarContext.isar,
          createFakeWeatherRemoteDatasource(),
        );

        final container = createContainer(
          overrides: [citiesRepositoryProvider.overrideWithValue(throwingRepo)],
        );

        await container
            .read(citiesNotifierProvider.notifier)
            .refresh(all: false);

        throwingRepo.throwOnGetAllSorted = true;
        await container.read(citiesNotifierProvider.notifier).deleteCard(card);

        final state = container.read(citiesNotifierProvider);
        expect(state.cards, isEmpty);
        expect(state.loadError, isFalse);
      },
    );

    test('addCard requires internet', () async {
      setTestConnectivity(false);

      final container = createContainer();

      await container
          .read(citiesNotifierProvider.notifier)
          .addCard(55.75, 37.62, 'Moscow', 'Moscow Oblast');

      expect(container.read(citiesNotifierProvider).cards, isEmpty);
    });

    test('reorder updates card order in state', () async {
      await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(id: 1, index: 0),
      );
      await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(
          id: 2,
          index: 1,
        ).copyWith(city: 'Berlin', district: 'Berlin'),
      );

      final container = createContainer(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
        ],
      );

      final notifier = container.read(citiesNotifierProvider.notifier);
      await notifier.refresh(all: false);
      await notifier.reorder(0, 2);

      final cards = container.read(citiesNotifierProvider).cards;
      expect(cards, hasLength(2));
      expect(cards.first.city, 'Berlin');
      expect(cards.last.city, 'Moscow');
    });

    test('reorder to top promotes main location and disables GPS', () async {
      await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(id: 1, index: 0),
      );
      await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(
          id: 2,
          index: 1,
          timestamp: DateTime(2026, 6, 5, 13),
        ).copyWith(city: 'Berlin', district: 'Berlin', lat: 52.52, lon: 13.41),
      );
      await seedMainWeatherCache(
        ctx.isarContext.isar,
        location: sampleGeoPlace(),
      );

      final settings = DomainMapper.settingsToDomain(ctx.bootstrap.settings)
          .copyWith(location: true);
      DomainMapper.applySettingsToIsar(settings, ctx.bootstrap.settings);
      await seedSettings(ctx.isarContext.isar, ctx.bootstrap.settings);

      final fakeHomeWidget = FakeHomeWidgetService();
      final container = createContainer(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
        ],
      );

      final notifier = container.read(citiesNotifierProvider.notifier);
      await notifier.refresh(all: false);
      expect(container.read(settingsProvider).location, isTrue);
      expect(container.read(locationCacheProvider).city, 'Moscow');

      await notifier.reorder(0, 2);

      final cards = container.read(citiesNotifierProvider).cards;
      expect(cards.first.city, 'Berlin');
      expect(cards.first.index, 0);

      expect(container.read(settingsProvider).location, isFalse);
      expect(container.read(locationCacheProvider).city, 'Berlin');

      final cached = await container
          .read(weatherRepositoryProvider)
          .readCache();
      expect(cached.location?.city, 'Berlin');
      expect(cached.location?.lat, 52.52);
      expect(cached.weather?.temperature2M, isNotNull);

      expect(fakeHomeWidget.updateCalls, greaterThan(0));
    });

    test('upsertDefaultFromMain inserts top card from main cache', () async {
      await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(id: 1, index: 0),
      );
      final berlinForecast = DomainMapper.forecastFromSavedPlace(
        completeSavedPlace().copyWith(
          city: 'Berlin',
          district: 'Berlin',
          lat: 52.52,
          lon: 13.41,
        ),
      );
      const berlinPlace = GeoPlace(
        lat: 52.52,
        lon: 13.41,
        city: 'Berlin',
        district: 'Berlin',
      );
      await seedMainWeatherCache(
        ctx.isarContext.isar,
        weather: berlinForecast,
        location: berlinPlace,
      );

      final container = createContainer(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
        ],
      );
      final notifier = container.read(citiesNotifierProvider.notifier);
      await notifier.refresh(all: false);

      await notifier.upsertDefaultFromMain(
        forecast: berlinForecast,
        location: berlinPlace,
        disableGps: true,
      );

      final cards = container.read(citiesNotifierProvider).cards;
      expect(cards, hasLength(2));
      expect(cards.first.city, 'Berlin');
      expect(cards.first.lat, 52.52);
      expect(cards.first.index, 0);
      expect(cards.last.city, 'Moscow');
    });

    test('upsertDefaultFromMain does not duplicate same coordinates', () async {
      await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(id: 1, index: 0),
      );
      await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(
          id: 2,
          index: 1,
        ).copyWith(city: 'Berlin', district: 'Berlin', lat: 52.52, lon: 13.41),
      );

      final berlinForecast = DomainMapper.forecastFromSavedPlace(
        completeSavedPlace().copyWith(
          city: 'Berlin',
          district: 'Berlin',
          lat: 52.52,
          lon: 13.41,
          temperature2M: [11.0, 12.0],
        ),
      );
      const berlinPlace = GeoPlace(
        lat: 52.52,
        lon: 13.41,
        city: 'Berlin',
        district: 'Berlin',
      );

      final container = createContainer(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
        ],
      );
      final notifier = container.read(citiesNotifierProvider.notifier);
      await notifier.refresh(all: false);

      await notifier.upsertDefaultFromMain(
        forecast: berlinForecast,
        location: berlinPlace,
      );

      final cards = container.read(citiesNotifierProvider).cards;
      expect(cards, hasLength(2));
      expect(cards.first.city, 'Berlin');
      expect(cards.first.temperature2M, [11.0, 12.0]);
      expect(cards.last.city, 'Moscow');
    });

    test(
      'upsertDefaultFromMain matches nearby coordinates without duplicate',
      () async {
        await seedSavedPlace(
          ctx.isarContext.isar,
          completeSavedPlace(id: 1, index: 0).copyWith(
            lat: 52.52001,
            lon: 13.41001,
            city: 'Berlin',
            district: 'Berlin',
          ),
        );

        final forecast = DomainMapper.forecastFromSavedPlace(
          completeSavedPlace().copyWith(
            city: 'Berlin',
            district: 'Berlin',
            lat: 52.52002,
            lon: 13.41002,
            temperature2M: [9.0, 10.0],
          ),
        );
        const place = GeoPlace(
          lat: 52.52002,
          lon: 13.41002,
          city: 'Berlin',
          district: 'Berlin',
        );

        final container = createContainer(
          overrides: [
            homeWidgetServiceProvider.overrideWithValue(
              FakeHomeWidgetService(),
            ),
          ],
        );
        final notifier = container.read(citiesNotifierProvider.notifier);
        await notifier.refresh(all: false);

        await notifier.upsertDefaultFromMain(
          forecast: forecast,
          location: place,
          createIfMissing: true,
        );

        final cards = container.read(citiesNotifierProvider).cards;
        expect(cards, hasLength(1));
        expect(cards.first.city, 'Berlin');
        expect(cards.first.temperature2M, [9.0, 10.0]);
      },
    );

    test(
      'upsertDefaultFromMain without create updates top on coordinate miss',
      () async {
        await seedSavedPlace(
          ctx.isarContext.isar,
          completeSavedPlace(id: 1, index: 0),
        );

        final forecast = DomainMapper.forecastFromSavedPlace(
          completeSavedPlace().copyWith(
            city: 'Berlin',
            district: 'Berlin',
            lat: 52.52,
            lon: 13.41,
            temperature2M: [7.0, 8.0],
          ),
        );
        const place = GeoPlace(
          lat: 52.52,
          lon: 13.41,
          city: 'Berlin',
          district: 'Berlin',
        );

        final container = createContainer(
          overrides: [
            homeWidgetServiceProvider.overrideWithValue(
              FakeHomeWidgetService(),
            ),
          ],
        );
        final notifier = container.read(citiesNotifierProvider.notifier);
        await notifier.refresh(all: false);

        await notifier.upsertDefaultFromMain(
          forecast: forecast,
          location: place,
          createIfMissing: false,
        );

        final cards = container.read(citiesNotifierProvider).cards;
        expect(cards, hasLength(1));
        expect(cards.first.city, 'Berlin');
        expect(cards.first.lat, 52.52);
        expect(cards.first.temperature2M, [7.0, 8.0]);
      },
    );

    test('upsertDefaultFromMain disables GPS when requested', () async {
      final settings = DomainMapper.settingsToDomain(ctx.bootstrap.settings)
          .copyWith(location: true);
      DomainMapper.applySettingsToIsar(settings, ctx.bootstrap.settings);
      await seedSettings(ctx.isarContext.isar, ctx.bootstrap.settings);

      final forecast = DomainMapper.forecastFromSavedPlace(
        completeSavedPlace(),
      );
      await seedMainWeatherCache(
        ctx.isarContext.isar,
        weather: forecast,
        location: sampleGeoPlace(),
      );

      final container = createContainer(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
        ],
      );
      expect(container.read(settingsProvider).location, isTrue);

      await container
          .read(citiesNotifierProvider.notifier)
          .upsertDefaultFromMain(
            forecast: forecast,
            location: sampleGeoPlace(),
            disableGps: true,
          );

      expect(container.read(settingsProvider).location, isFalse);
      expect(container.read(citiesNotifierProvider).cards.first.city, 'Moscow');
    });

    test('addCard online persists new city', () async {
      final container = createContainer();

      await container
          .read(citiesNotifierProvider.notifier)
          .addCard(52.52, 13.41, 'Berlin', 'Berlin');

      final cards = container.read(citiesNotifierProvider).cards;
      expect(cards, hasLength(1));
      expect(cards.first.city, 'Berlin');
    });

    test('updateCard refreshes card from remote', () async {
      final card = await seedSavedPlace(
        ctx.isarContext.isar,
        completeSavedPlace(),
      );

      final container = createContainer();
      await container.read(citiesNotifierProvider.notifier).refresh(all: false);

      await container.read(citiesNotifierProvider.notifier).updateCard(card);

      expect(container.read(citiesNotifierProvider).cards.first.city, 'Moscow');
    });
  });
}

class _DelayedCitiesRepository extends IsarCitiesRepository {
  _DelayedCitiesRepository(super.isar, super.remote, this._gate);

  final Completer<void> _gate;

  @override
  Future<SavedPlace> fetchCard(
    double lat,
    double lon,
    String city,
    String district,
  ) async {
    await _gate.future;
    return super.fetchCard(lat, lon, city, district);
  }
}
