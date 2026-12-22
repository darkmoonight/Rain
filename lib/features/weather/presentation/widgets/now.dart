import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/image_cache_size.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/core/settings/app_settings_notifier.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/i18n/tr.dart';

class Now extends ConsumerWidget {
  const Now({
    super.key,
    required this.weather,
    required this.degree,
    required this.time,
    required this.timeDay,
    required this.timeNight,
    required this.tempMax,
    required this.tempMin,
    required this.feels,
    this.updatedAt,
    this.dayNightTime,
  });

  final String time;
  final String timeDay;
  final String timeNight;
  final int weather;
  final double degree;
  final double tempMax;
  final double tempMin;
  final double feels;
  final DateTime? updatedAt;

  /// Wall-clock override for day/night icons; defaults to [time].
  final String? dayNightTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final units = ref.watch(unitFormatProvider);
    final statusWeather = ref.watch(statusWeatherProvider);
    final statusData = ref.watch(statusDataProvider);

    return units.largeElement
        ? _buildLargeElementLayout(context, ref, statusWeather, statusData)
        : _buildCompactElementLayout(context, ref, statusWeather, statusData);
  }

  Widget _buildLargeElementLayout(
    BuildContext context,
    WidgetRef ref,
    StatusWeather statusWeather,
    StatusData statusData,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Gap(15),
          _buildWeatherImage(context, statusWeather, 200),
          _buildTemperatureText(context, statusData, degree),
          Text(
            statusWeather.getText(weather),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Gap(5),
          _buildDateText(context, ref),
          _buildUpdatedAtText(context, statusData),
        ],
      ),
    );
  }

  Widget _buildCompactElementLayout(
    BuildContext context,
    WidgetRef ref,
    StatusWeather statusWeather,
    StatusData statusData,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.only(
          top: 18,
          bottom: 18,
          left: 25,
          right: 15,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateText(context, ref),
                  const Gap(5),
                  Text(
                    statusWeather.getText(weather),
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  _buildFeelsLikeText(context, statusData),
                  const Gap(30),
                  _buildTemperatureCompactText(context, statusData),
                  const Gap(5),
                  _buildMinMaxTemperatureText(context, statusData),
                  _buildUpdatedAtText(context, statusData),
                ],
              ),
            ),
            _buildWeatherImage(context, statusWeather, 140),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherImage(
    BuildContext context,
    StatusWeather statusWeather,
    double height,
  ) => Image.asset(
    statusWeather.getImageNow(
      weather,
      dayNightTime ?? time,
      timeDay,
      timeNight,
    ),
    fit: BoxFit.fill,
    height: height,
    cacheHeight: imageCachePixels(context, height),
  );

  Widget _buildTemperatureText(
    BuildContext context,
    StatusData statusData,
    double value,
  ) {
    return Text(
      statusData.getDegree(value),
      style: Theme.of(context).textTheme.displayLarge
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _buildUpdatedAtText(BuildContext context, StatusData statusData) {
    final updatedAt = this.updatedAt;
    if (updatedAt == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Text(
        '${'lastUpdated'.tr}: ${statusData.formatUpdatedAt(updatedAt)}',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }

  Widget _buildDateText(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final date = TimeIndexHelper.parseForecastDate(time);
    return Text(
      TimeIndexHelper.formatCalendarDate(date, locale.languageCode),
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  Widget _buildFeelsLikeText(BuildContext context, StatusData statusData) =>
      Text(
        '${'feels'.tr} ${statusData.getDegree(feels)}',
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      );

  Widget _buildTemperatureCompactText(
    BuildContext context,
    StatusData statusData,
  ) => Text(
    statusData.getDegree(degree),
    style: Theme.of(context).textTheme.displayMedium
        ?.copyWith(fontWeight: FontWeight.w600),
  );

  Widget _buildMinMaxTemperatureText(
    BuildContext context,
    StatusData statusData,
  ) => Text(
    '↑${statusData.getDegree(tempMax)} ↓${statusData.getDegree(tempMin)}',
    style: Theme.of(context).textTheme.titleMedium,
  );
}
