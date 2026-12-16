import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/core/utils/show_snack_bar.dart';
import 'package:rain/core/weather/cache_display_helper.dart';
import 'package:rain/core/widgets/async_state_views.dart';
import 'package:rain/core/widgets/text_form.dart';
import 'package:rain/features/cities/domain/weather_card_validator.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/features/cities/presentation/widgets/place_card_list.dart';
import 'package:rain/features/cities/presentation/widgets/place_card_shimmer.dart';

/// Searchable, refreshable list of saved city weather cards.
class PlaceList extends ConsumerStatefulWidget {
  const PlaceList({super.key});

  @override
  ConsumerState<PlaceList> createState() => _PlaceListState();
}

/// State for [PlaceList], managing search filtering and pull-to-refresh.
class _PlaceListState extends ConsumerState<PlaceList> {
  final searchTasks = TextEditingController();
  String filter = '';

  /// Disposes the search text controller.
  @override
  void dispose() {
    searchTasks.dispose();
    super.dispose();
  }

  /// Updates the lowercase search filter and rebuilds the list.
  void applyFilter(String value) =>
      setState(() => filter = value.toLowerCase());

  /// Clears the search field and resets the filter.
  void clearSearch() {
    searchTasks.clear();
    applyFilter('');
  }

  /// Refreshes all cards from the network when online, otherwise reloads from local storage.
  Future<void> _refreshAll() =>
      ref.read(citiesNotifierProvider.notifier).refresh(all: true);

  /// Builds loading, error, empty, or filtered card list states.
  @override
  Widget build(BuildContext context) {
    final cities = ref.watch(
      citiesNotifierProvider.select(
        (s) => (cards: s.cards, isLoading: s.isLoading, loadError: s.loadError),
      ),
    );
    ref.listen(citiesNotifierProvider, (previous, next) {
      if (next.userMessage != null &&
          next.userMessageId != previous?.userMessageId) {
        final message = next.userMessage!;
        showSnackBar(message.key.tr, isError: message.isError);
        ref.read(citiesNotifierProvider.notifier).clearUserMessage();
      }
    });
    final hasDisplayableCards = WeatherCardValidator.filterComplete(
      cities.cards,
    ).isNotEmpty;

    if (shouldShowInitialShimmer(
      isLoading: cities.isLoading,
      hasCachedContent: hasDisplayableCards,
    )) {
      return const PlaceCardsLoadingView();
    }
    if (cities.loadError && cities.cards.isEmpty) {
      return ErrorRetryStateView(
        message: 'citiesLoadError'.tr,
        onRetry: () => _refreshAll(),
      );
    }
    if (cities.cards.isEmpty) {
      return EmptyMessageStateView(message: 'noWeatherCard'.tr);
    }

    return Column(
      children: [
        if (cities.loadError)
          MaterialBanner(
            content: Text('citiesLoadError'.tr),
            actions: [
              TextButton(onPressed: _refreshAll, child: Text('retry'.tr)),
            ],
          ),
        MyTextForm(
          labelText: 'search'.tr,
          type: TextInputType.text,
          icon: const Icon(IconsaxPlusLinear.search_normal_1, size: 20),
          variant: TextFieldVariant.card,
          controller: searchTasks,
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          onChanged: applyFilter,
          iconButton: filter.isNotEmpty
              ? IconButton(
                  onPressed: clearSearch,
                  icon: Icon(
                    IconsaxPlusLinear.close_circle,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                )
              : null,
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshAll,
            child: PlaceCardList(cards: cities.cards, searchCity: filter),
          ),
        ),
      ],
    );
  }
}
