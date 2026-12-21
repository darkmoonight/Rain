import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/di/city_clock_provider.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/list_safe_at.dart';
import 'package:rain/core/utils/location_label.dart';
import 'package:rain/domain/services/weather_card_validator.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/image_cache_size.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/domain/entities/entities.dart';

/// Compact summary card for a complete saved city weather entry.
class PlaceCard extends ConsumerWidget {
  const PlaceCard({
    super.key,
    required this.card,
    this.isDefault = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
  });

  /// Builds a [PlaceCard] from [card], or null when required data is missing.
  static PlaceCard? tryFromSavedPlace(
    SavedPlace card, {
    bool isDefault = false,
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 8,
    ),
  }) {
    if (!WeatherCardValidator.isComplete(card)) return null;
    return PlaceCard(card: card, isDefault: isDefault, margin: margin);
  }

  final SavedPlace card;

  /// Whether this is the default/home city card.
  final bool isDefault;

  /// Outer card margin.
  final EdgeInsetsGeometry margin;

  /// Builds the card showing current temperature, conditions, location, and time.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clockSkewSeconds = ref.watch(
      settingsProvider.select((s) => s.clockSkewSeconds),
    );
    final statusWeather = ref.watch(statusWeatherProvider);
    final statusData = ref.watch(statusDataProvider);
    final clock = LocationClock.fromSavedPlace(
      card,
      settingsClockSkewSeconds: clockSkewSeconds,
    );
    final time = card.time;
    final timeDaily = card.timeDaily;
    if (time == null ||
        time.isEmpty ||
        timeDaily == null ||
        timeDaily.isEmpty) {
      return const SizedBox.shrink();
    }
    final currentTimeIndex = TimeIndexHelper.getTime(time, clock);
    final currentDayIndex = TimeIndexHelper.getDay(timeDaily, clock);
    final weatherCode = card.weathercode.at(currentTimeIndex) ?? 0;
    final sunrise = card.sunrise.at(currentDayIndex) ?? '';
    final sunset = card.sunset.at(currentDayIndex) ?? '';

    return Card(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            statusData.getDegree(
                              card.temperature2M.at(currentTimeIndex),
                            ),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const Gap(7),
                          Expanded(
                            child: Text(
                              statusWeather.getText(weatherCode),
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontWeight: FontWeight.w400,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const Gap(10),
                      Text(
                        formatLocationLabel(card.city!, card.district!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      const Gap(5),
                      _CityWallClock(clock: clock, statusData: statusData),
                    ],
                  ),
                ),
                Image.asset(
                  statusWeather.getImageNow(
                    weatherCode,
                    TimeIndexHelper.wallClockTimeString(clock),
                    sunrise,
                    sunset,
                  ),
                  width: 512 / AppConstants.dailyExtendedListIconScale,
                  height: 512 / AppConstants.dailyExtendedListIconScale,
                  cacheWidth: imageCachePixels(
                    context,
                    512 / AppConstants.dailyExtendedListIconScale,
                  ),
                  cacheHeight: imageCachePixels(
                    context,
                    512 / AppConstants.dailyExtendedListIconScale,
                  ),
                ),
              ],
            ),
          ),
          if (isDefault)
            const Positioned(top: 8, right: 8, child: _MainPlaceBadge()),
        ],
      ),
    );
  }
}

/// Corner mark for the default/home city.
class _MainPlaceBadge extends StatelessWidget {
  const _MainPlaceBadge();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Icon(
      IconsaxPlusBold.home_2,
      size: 16,
      color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
    );
  }
}

/// Live wall-clock label for a city card (shared 30s ticker).
class _CityWallClock extends ConsumerWidget {
  const _CityWallClock({required this.clock, required this.statusData});

  final LocationClock clock;
  final StatusData statusData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(cityWallClockTickProvider);
    return Text(
      '${'time'.tr}: ${statusData.getWallClockFormat(TimeIndexHelper.wallClockNow(clock))}',
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w400,
      ),
    );
  }
}
