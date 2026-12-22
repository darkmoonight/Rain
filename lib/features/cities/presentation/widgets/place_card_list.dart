import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/core/utils/show_snack_bar.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/widgets/confirmation_dialog.dart';
import 'package:rain/domain/services/weather_card_validator.dart';
import 'package:rain/features/cities/presentation/view/place_info.dart';
import 'package:rain/features/cities/presentation/widgets/weather_card_tile.dart';
import 'package:reorderables/reorderables.dart';
import 'package:rain/domain/entities/entities.dart';

/// Phone uses a reorderable list; wider screens use a multi-column grid.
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
    final canReorder = searchCity.isEmpty;

    bool isDefaultAt(int index) {
      final card = filtered[index];
      return searchCity.isEmpty ? index == 0 : card.id == defaultId;
    }

    if (columns == 1) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          ReorderableSliverList(
            delegate: ReorderableSliverChildBuilderDelegate((context, index) {
              final card = filtered[index];
              return _DismissibleCard(
                card: card,
                isDefault: isDefaultAt(index),
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              );
            }, childCount: filtered.length),
            onReorder: canReorder
                ? (oldIndex, newIndex) => ref
                      .read(citiesNotifierProvider.notifier)
                      .reorder(oldIndex, newIndex)
                : (_, _) {},
          ),
        ],
      );
    }

    const gridGap = 12.0;
    const gridCardMargin = EdgeInsets.symmetric(vertical: 8);

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: inset),
          sliver: SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cellWidth =
                    (constraints.maxWidth - gridGap * (columns - 1)) / columns;
                return ReorderableWrap(
                  enableReorder: canReorder,
                  needsLongPressDraggable: true,
                  maxMainAxisCount: columns,
                  spacing: gridGap,
                  runSpacing: 0,
                  scrollPhysics: const NeverScrollableScrollPhysics(),
                  onReorder: canReorder
                      ? (oldIndex, newIndex) => ref
                            .read(citiesNotifierProvider.notifier)
                            .reorder(oldIndex, newIndex)
                      : (_, _) {},
                  children: [
                    for (var i = 0; i < filtered.length; i++)
                      SizedBox(
                        key: ValueKey('grid-${filtered[i].id}'),
                        width: cellWidth,
                        child: _DismissibleCard(
                          card: filtered[i],
                          isDefault: isDefaultAt(i),
                          margin: gridCardMargin,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _DismissibleCard extends ConsumerWidget {
  const _DismissibleCard({
    required this.card,
    required this.isDefault,
    required this.margin,
  });
  final SavedPlace card;
  final bool isDefault;
  final EdgeInsetsGeometry margin;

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
      if (!confirmed) return false;
      try {
        await ref.read(citiesNotifierProvider.notifier).deleteCard(card);
        return true;
      } catch (e, st) {
        debugLogError('PlaceCardList.deleteCard', e, st);
        if (context.mounted) {
          showSnackBar('error_occurred'.tr, isError: true);
        }
        return false;
      }
    },
    child: GestureDetector(
      onTap: () => NavigationHelper.toDownToUp(
        context,
        () => PlaceInfo(cardId: card.id),
      ),
      child: WeatherCardTile(card: card, isDefault: isDefault, margin: margin),
    ),
  );
}
