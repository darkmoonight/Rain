import '../../helpers/fake_notifiers.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/test_bootstrap.dart';
import '../../helpers/widget_test_harness.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/widgets/text_form.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/features/cities/presentation/view/place_list.dart';
import 'package:rain/features/cities/presentation/widgets/place_card.dart';
import 'package:rain/features/cities/presentation/widgets/place_card_list.dart';
import 'package:rain/features/cities/presentation/widgets/place_card_shimmer.dart';
import 'package:rain/features/cities/presentation/widgets/weather_card_tile.dart';
import 'package:reorderables/reorderables.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  late TestBootstrapContext ctx;

  setUp(() async {
    ctx = await createTestBootstrap();
    setTestConnectivity(true);
  });

  group('PlaceCard', () {
    test('tryFromSavedPlace returns null for incomplete card', () {
      expect(PlaceCard.tryFromSavedPlace(const SavedPlace(city: 'X')), isNull);
    });

    test('tryFromSavedPlace builds widget for complete card', () {
      final widget = PlaceCard.tryFromSavedPlace(completeSavedPlace());
      expect(widget, isNotNull);
      expect(widget!.card.city, 'Moscow');
    });

    testWidgets('renders city and temperature', (tester) async {
      final cardWidget = PlaceCard.tryFromSavedPlace(completeSavedPlace())!;

      await pumpRainWidget(tester, cardWidget, bootstrap: ctx.bootstrap);

      expect(find.textContaining('Moscow'), findsWidgets);
    });

    testWidgets('shows home icon only when isDefault', (tester) async {
      await pumpRainWidget(
        tester,
        PlaceCard(card: completeSavedPlace(), isDefault: true),
        bootstrap: ctx.bootstrap,
      );
      expect(find.byIcon(IconsaxPlusBold.home_2), findsOneWidget);

      await pumpRainWidget(
        tester,
        PlaceCard(card: completeSavedPlace(), isDefault: false),
        bootstrap: ctx.bootstrap,
      );
      expect(find.byIcon(IconsaxPlusBold.home_2), findsNothing);
    });
  });

  group('WeatherCardTile', () {
    testWidgets('renders complete card tile', (tester) async {
      await pumpRainWidget(
        tester,
        WeatherCardTile(card: completeSavedPlace()),
        bootstrap: ctx.bootstrap,
      );

      expect(find.byType(PlaceCard), findsOneWidget);
    });

    testWidgets('renders invalid tile for incomplete card', (tester) async {
      await pumpRainWidget(
        tester,
        const WeatherCardTile(card: SavedPlace(city: 'Broken')),
        bootstrap: ctx.bootstrap,
      );

      expect(find.byType(InvalidWeatherCard), findsOneWidget);
    });
  });

  group('PlaceCardList', () {
    testWidgets('confirm dismiss removes card without error banner', (
      tester,
    ) async {
      final card = completeSavedPlace();

      await pumpRainWidget(
        tester,
        SizedBox(
          height: 400,
          child: Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: PlaceCardList(cards: [card], searchCity: ''),
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final cities = ref.watch(citiesNotifierProvider);
                    if (cities.loadError) {
                      return const Text('Failed to load cities');
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(
            () => _DeletableCitiesNotifier([card]),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(WeatherCardTile), findsOneWidget);

      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.byType(WeatherCardTile), findsNothing);
      expect(find.text('Failed to load cities'), findsNothing);
    });

    // Real notifier + Isar in testWidgets: use cities_notifier_test deleteCard;
    // Dismissible UI path covered by _DeletableCitiesNotifier test above.

    testWidgets('filters cards by search query', (tester) async {
      final moscow = completeSavedPlace().copyWith(city: 'Moscow');
      final berlin = completeSavedPlace().copyWith(
        city: 'Berlin',
        district: 'Berlin',
      );

      await pumpRainWidget(
        tester,
        Scaffold(
          body: PlaceCardList(cards: [moscow, berlin], searchCity: 'berlin'),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(
            () => CitiesWithCardsNotifier([moscow, berlin]),
          ),
        ],
      );
      await tester.pump();

      expect(find.textContaining('Berlin'), findsWidgets);
      expect(find.textContaining('Moscow'), findsNothing);
    });

    testWidgets('renders cards from notifier state', (tester) async {
      await pumpRainWidget(
        tester,
        Scaffold(
          body: PlaceCardList(cards: [completeSavedPlace()], searchCity: ''),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(_TestCitiesNotifier.new),
        ],
      );
      await tester.pump();

      expect(find.byType(WeatherCardTile), findsOneWidget);
    });

    testWidgets('uses reorderable list on phone width', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cards = [
        completeSavedPlace().copyWith(id: 1, city: 'A'),
        completeSavedPlace().copyWith(id: 2, city: 'B', district: 'B'),
      ];
      await pumpRainWidget(
        tester,
        Scaffold(
          body: PlaceCardList(cards: cards, searchCity: ''),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(
            () => CitiesWithCardsNotifier(cards),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(ReorderableSliverList), findsOneWidget);
      expect(find.byType(ReorderableWrap), findsNothing);
      expect(find.byType(WeatherCardTile), findsNWidgets(2));
    });

    testWidgets('uses two-column reorderable wrap on tablet', (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cards = [
        completeSavedPlace().copyWith(id: 1, city: 'A'),
        completeSavedPlace().copyWith(id: 2, city: 'B', district: 'B'),
        completeSavedPlace().copyWith(id: 3, city: 'C', district: 'C'),
      ];
      await pumpRainWidget(
        tester,
        Scaffold(
          body: PlaceCardList(cards: cards, searchCity: ''),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(
            () => CitiesWithCardsNotifier(cards),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(ReorderableWrap), findsOneWidget);
      expect(find.byType(ReorderableSliverList), findsNothing);
      expect(find.byType(WeatherCardTile), findsNWidgets(3));

      final first = tester.getTopLeft(find.byType(WeatherCardTile).at(0));
      final second = tester.getTopLeft(find.byType(WeatherCardTile).at(1));
      expect(second.dx, greaterThan(first.dx + 100));
      expect((second.dy - first.dy).abs(), lessThan(40));
    });

    testWidgets('uses three columns on desktop width', (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cards = [
        for (var i = 0; i < 3; i++)
          completeSavedPlace().copyWith(
            id: i + 1,
            city: 'City$i',
            district: 'D$i',
          ),
      ];
      await pumpRainWidget(
        tester,
        Scaffold(
          body: PlaceCardList(cards: cards, searchCity: ''),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(
            () => CitiesWithCardsNotifier(cards),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(ReorderableWrap), findsOneWidget);
      final left = tester.getTopLeft(find.byType(WeatherCardTile).at(0));
      final mid = tester.getTopLeft(find.byType(WeatherCardTile).at(1));
      final right = tester.getTopLeft(find.byType(WeatherCardTile).at(2));
      expect(mid.dx, greaterThan(left.dx + 50));
      expect(right.dx, greaterThan(mid.dx + 50));
      expect((mid.dy - left.dy).abs(), lessThan(40));
      expect((right.dy - left.dy).abs(), lessThan(40));
    });
  });

  group('PlaceCardsLoadingView', () {
    testWidgets('renders multi-column skeleton on tablet', (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceCardsLoadingView(count: 4)),
        bootstrap: ctx.bootstrap,
      );
      await tester.pump();

      expect(find.byType(PlaceCardShimmer), findsNWidgets(4));
      final first = tester.getTopLeft(find.byType(PlaceCardShimmer).at(0));
      final second = tester.getTopLeft(find.byType(PlaceCardShimmer).at(1));
      expect(second.dx, greaterThan(first.dx + 100));
    });
  });

  group('PlaceList', () {
    testWidgets('search and cards share outer inset on tablet', (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cards = [
        completeSavedPlace().copyWith(id: 1, city: 'A'),
        completeSavedPlace().copyWith(id: 2, city: 'B', district: 'B'),
        completeSavedPlace().copyWith(id: 3, city: 'C', district: 'C'),
      ];
      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(
            () => CitiesWithCardsNotifier(cards),
          ),
        ],
      );
      await tester.pump();

      // MyTextForm/Card margin is inward; PlaceCard grid margin is vertical-only.
      final inset = ResponsiveUtils.getResponsivePadding(
        tester.element(find.byType(PlaceList)),
      );
      final searchLeft = tester.getTopLeft(find.byType(MyTextForm)).dx + inset;
      final cardLeft = tester.getTopLeft(find.byType(PlaceCard).first).dx;
      expect((searchLeft - cardLeft).abs(), lessThan(2));
    });

    testWidgets('shows shimmer placeholders while loading', (tester) async {
      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(LoadingCitiesNotifier.new),
        ],
      );
      await tester.pump();

      expect(find.byType(PlaceCardsLoadingView), findsOneWidget);
      expect(find.byType(PlaceCardShimmer), findsNWidgets(4));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(Shimmer), findsWidgets);
    });

    testWidgets('place list shimmer stays within content width and centered', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(LoadingCitiesNotifier.new),
        ],
      );
      await tester.pump();

      final shimmer = tester.getRect(find.byType(PlaceCardsLoadingView));
      final maxWidth = ResponsiveUtils.getMaxContentWidth(
        tester.element(find.byType(PlaceList)),
      );
      expect(shimmer.width, lessThanOrEqualTo(maxWidth));
      expect(shimmer.center.dx, closeTo(1400 / 2, 1));
    });

    testWidgets('keeps cached cards visible while loading', (tester) async {
      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(_LoadingWithCardsNotifier.new),
        ],
      );
      await tester.pump();

      expect(find.byType(PlaceCardsLoadingView), findsNothing);
      expect(find.byType(WeatherCardTile), findsOneWidget);
      expect(find.textContaining('Moscow'), findsWidgets);
    });

    testWidgets('shows Add a city when list is empty without loadError', (
      tester,
    ) async {
      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(IdleCitiesNotifier.new),
        ],
      );
      await tester.pump();

      expect(find.text('Add a city'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.text('Failed to load cities'), findsNothing);
    });

    testWidgets('shows Retry when loadError with empty cards', (tester) async {
      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(_EmptyLoadErrorNotifier.new),
        ],
      );
      await tester.pump();

      expect(find.text('Failed to load cities'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Add a city'), findsNothing);
    });

    testWidgets('filters cards via search field', (tester) async {
      final moscow = completeSavedPlace().copyWith(city: 'Moscow');
      final berlin = completeSavedPlace().copyWith(
        city: 'Berlin',
        district: 'Berlin',
      );

      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(
            () => CitiesWithCardsNotifier([moscow, berlin]),
          ),
        ],
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'berlin');
      await tester.pump();

      expect(find.textContaining('Berlin'), findsWidgets);
      expect(find.textContaining('Moscow'), findsNothing);
    });

    testWidgets('pull-to-refresh calls notifier refresh', (tester) async {
      final tracking = _RefreshTrackingCitiesNotifier([completeSavedPlace()]);

      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [citiesNotifierProvider.overrideWith(() => tracking)],
      );
      await tester.pump();

      await tester.drag(find.byType(RefreshIndicator), const Offset(0, 300));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(tracking.refreshCalls, greaterThan(0));
    });

    testWidgets('shows error banner when refresh fails with cards', (
      tester,
    ) async {
      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(_CitiesWithErrorNotifier.new),
        ],
      );
      await tester.pump();

      expect(find.text('Failed to load cities'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('renders saved cards in list', (tester) async {
      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceList()),
        bootstrap: ctx.bootstrap,
        overrides: [
          citiesNotifierProvider.overrideWith(
            () => CitiesWithCardsNotifier([completeSavedPlace()]),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(WeatherCardTile), findsOneWidget);
      expect(find.textContaining('Moscow'), findsWidgets);
    });
  });
}

class _LoadingWithCardsNotifier extends CitiesNotifier {
  @override
  CitiesState build() =>
      CitiesState(cards: [completeSavedPlace()], isLoading: true);
}

class _TestCitiesNotifier extends CitiesNotifier {
  @override
  CitiesState build() => CitiesState(cards: [completeSavedPlace()]);
}

class _CitiesWithErrorNotifier extends CitiesNotifier {
  @override
  CitiesState build() =>
      CitiesState(cards: [completeSavedPlace()], loadError: true);
}

class _EmptyLoadErrorNotifier extends CitiesNotifier {
  @override
  CitiesState build() => const CitiesState(isLoading: false, loadError: true);
}

class _DeletableCitiesNotifier extends CitiesNotifier {
  _DeletableCitiesNotifier(this.initialCards);

  final List<SavedPlace> initialCards;

  @override
  CitiesState build() => CitiesState(cards: initialCards, isLoading: false);

  @override
  Future<void> deleteCard(SavedPlace card) async {
    state = state.copyWith(
      cards: state.cards.where((c) => c.id != card.id).toList(),
      loadError: false,
    );
  }
}

class _RefreshTrackingCitiesNotifier extends CitiesNotifier {
  _RefreshTrackingCitiesNotifier(this.cards);

  final List<SavedPlace> cards;
  int refreshCalls = 0;

  @override
  CitiesState build() => CitiesState(cards: cards, isLoading: false);

  @override
  Future<void> refresh({bool all = true}) async {
    refreshCalls++;
  }
}
