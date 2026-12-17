import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/core/utils/location_label.dart';
import 'package:rain/features/cities/presentation/widgets/place_card.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/domain/entities/entities.dart';

/// Renders a saved card as [PlaceCard] or a retry placeholder when incomplete.
class WeatherCardTile extends ConsumerWidget {
  const WeatherCardTile({
    super.key,
    required this.card,
    this.isDefault = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
  });

  final SavedPlace card;

  /// Whether this tile is the list-top / home location (house icon).
  final bool isDefault;

  /// Forwarded to [PlaceCard] / [InvalidWeatherCard].
  final EdgeInsetsGeometry margin;

  /// Builds a [PlaceCard] or [InvalidWeatherCard] for the given [card].
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeCard = PlaceCard.tryFromSavedPlace(
      card,
      isDefault: isDefault,
      margin: margin,
    );
    if (placeCard != null) return placeCard;
    return InvalidWeatherCard(card: card, margin: margin);
  }
}

/// Fallback tile shown when a saved card lacks complete forecast data.
class InvalidWeatherCard extends ConsumerWidget {
  const InvalidWeatherCard({
    super.key,
    required this.card,
    this.margin = const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
  });

  final SavedPlace card;

  /// Outer card margin (match [PlaceCard] in list vs grid).
  final EdgeInsetsGeometry margin;

  /// Builds an error tile with location label and a refresh action.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = formatLocationLabel(card.city, card.district);

    return Card(
      margin: margin,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.isEmpty ? 'city'.tr : label,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'citiesLoadError'.tr,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () =>
                  ref.read(citiesNotifierProvider.notifier).updateCard(card),
              icon: const Icon(IconsaxPlusLinear.refresh),
            ),
          ],
        ),
      ),
    );
  }
}
