import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/core/widgets/confirmation_dialog.dart';
import 'package:rain/features/cities/domain/weather_card_validator.dart';
import 'package:rain/features/cities/presentation/view/place_info.dart';
import 'package:rain/features/cities/presentation/widgets/weather_card_tile.dart';
import 'package:reorderables/reorderables.dart';
import 'package:rain/domain/entities/entities.dart';

/// Reorderable list of saved city cards with swipe-to-delete.
///
/// Receives [cards] from the parent so only one widget watches cities state.
class PlaceCardList extends ConsumerWidget {
  const PlaceCardList({
    super.key,
    required this.cards,
    required this.searchCity,
  });

  final List<SavedPlace> cards;
  final String searchCity;

  /// Builds a filtered, reorderable sliver list of [SavedPlace] tiles.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = cards
        .where((card) => WeatherCardValidator.matchesSearch(card, searchCity))
        .toList();
    final defaultId = cards.isEmpty ? null : cards.first.id;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        ReorderableSliverList(
          delegate: ReorderableSliverChildBuilderDelegate((context, index) {
            final card = filtered[index];
            // Unfiltered list: builder index tracks drag immediately.
            // Filtered search: only the real list-top city is home.
            final isDefault = searchCity.isEmpty
                ? index == 0
                : card.id == defaultId;
            return _DismissibleCard(card: card, isDefault: isDefault);
          }, childCount: filtered.length),
          onReorder: searchCity.isEmpty
              ? (oldIndex, newIndex) => ref
                    .read(citiesNotifierProvider.notifier)
                    .reorder(oldIndex, newIndex)
              : (_, _) {},
        ),
      ],
    );
  }
}

/// Swipeable wrapper that navigates to detail or deletes a city card.
class _DismissibleCard extends ConsumerWidget {
  const _DismissibleCard({required this.card, required this.isDefault});
  final SavedPlace card;
  final bool isDefault;

  /// Builds a [Dismissible] tile that opens [PlaceInfo] or confirms deletion.
  @override
  Widget build(BuildContext context, WidgetRef ref) => Dismissible(
    key: ValueKey(card.id),
    direction: DismissDirection.endToStart,
    background: Container(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(right: AppConstants.dismissIconInset),
        child: Icon(
          IconsaxPlusLinear.trash_square,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    ),
    confirmDismiss: (_) async {
      final confirmed = await showDeleteConfirmation(
        context: context,
        title: 'deletedCardWeather',
        message: 'deletedCardWeatherQuery',
      );
      if (confirmed) {
        await ref.read(citiesNotifierProvider.notifier).deleteCard(card);
      }
      return confirmed;
    },
    child: GestureDetector(
      onTap: () => NavigationHelper.toDownToUp(
        context,
        () => PlaceInfo(cardId: card.id),
      ),
      child: WeatherCardTile(card: card, isDefault: isDefault),
    ),
  );
}
