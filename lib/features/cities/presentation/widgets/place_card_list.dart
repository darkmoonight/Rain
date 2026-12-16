import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/widgets/confirmation_dialog.dart';
import 'package:rain/features/cities/domain/weather_card_validator.dart';
import 'package:rain/features/cities/presentation/view/place_info.dart';
import 'package:rain/features/cities/presentation/widgets/weather_card_tile.dart';
import 'package:reorderables/reorderables.dart';
import 'package:rain/domain/entities/entities.dart';

/// Saved city cards: reorderable list on phone, multi-column grid on wider screens.
class PlaceCardList extends ConsumerWidget {
  const PlaceCardList({
    super.key,
    required this.cards,
    required this.searchCity,
  });

  final List<SavedPlace> cards;
  final String searchCity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = cards
        .where((card) => WeatherCardValidator.matchesSearch(card, searchCity))
        .toList();
    final defaultId = cards.isEmpty ? null : cards.first.id;
    final columns = ResponsiveUtils.getGridCrossAxisCount(context);
    final inset = ResponsiveUtils.getResponsivePadding(context);

    if (columns == 1) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          ReorderableSliverList(
            delegate: ReorderableSliverChildBuilderDelegate((context, index) {
              final card = filtered[index];
              // Home = index 0 unfiltered; else real list-top id.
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

    final rowCount = (filtered.length / columns).ceil();
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: inset),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, rowIndex) {
              final start = rowIndex * columns;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var col = 0; col < columns; col++)
                    Expanded(
                      child: start + col < filtered.length
                          ? _DismissibleCard(
                              card: filtered[start + col],
                              isDefault: searchCity.isEmpty
                                  ? start + col == 0
                                  : filtered[start + col].id == defaultId,
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              );
            }, childCount: rowCount),
          ),
        ),
      ],
    );
  }
}

class _DismissibleCard extends ConsumerWidget {
  const _DismissibleCard({required this.card, required this.isDefault});
  final SavedPlace card;
  final bool isDefault;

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
