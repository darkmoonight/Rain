import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/image_cache_size.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/settings/app_settings_notifier.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/weather/daily_display_helper.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_forecast_anchor.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/domain/entities/entities.dart';

/// Daily forecast preview embedded in the main weather detail view.
class DailyContainer extends ConsumerStatefulWidget {
  const DailyContainer({
    super.key,
    required this.weatherData,
    required this.dayIndex,
    required this.hourIndex,
    required this.onTap,
  });

  final SavedPlace weatherData;
  final int dayIndex;
  final int hourIndex;
  final VoidCallback onTap;

  @override
  ConsumerState<DailyContainer> createState() => _DailyContainerState();
}

/// Renders the preview list and more-info action for [DailyContainer].
class _DailyContainerState extends ConsumerState<DailyContainer> {
  static const _inkWellBorderRadius = BorderRadius.all(Radius.circular(16));

  late final DailyForecastAnchor _anchor = DailyForecastAnchor(
    dayIndex: widget.dayIndex,
    hourIndex: widget.hourIndex,
  );

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final statusData = ref.watch(statusDataProvider);
    final labelLarge = Theme.of(context).textTheme.labelLarge;
    final weatherData = widget.weatherData;
    final previewDays =
        (weatherData.weathercodeDaily?.length ?? 0) - widget.dayIndex;
    final previewLimit = ResponsiveUtils.weatherDailyPreviewCount(context);

    if (previewDays <= 0) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.cardBottomMargin),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingL,
          vertical: AppConstants.spacingS,
        ),
        child: Column(
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: previewDays.clamp(0, previewLimit),
              itemBuilder: (_, offset) => _buildDailyItem(
                weatherData,
                widget.dayIndex + offset,
                locale.languageCode,
                statusData,
                labelLarge,
              ),
            ),
            const Divider(),
            _buildMoreInfoButton(context),
          ],
        ),
      ),
    );
  }

  /// Builds one tappable daily row that opens [DailyCardInfo] at [index].
  Widget _buildDailyItem(
    SavedPlace weatherData,
    int index,
    String languageCode,
    StatusData statusData,
    TextStyle? labelLarge,
  ) => InkWell(
    borderRadius: _inkWellBorderRadius,
    onTap: () => _anchor.openDetail(context, weatherData, index),
    child: Container(
      margin: const EdgeInsets.symmetric(
        vertical: AppConstants.dailyCardMarginVertical,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              DailyDisplayHelper.previewDayLabel(
                listIndex: index,
                dayIndex: widget.dayIndex,
                date: (weatherData.timeDaily ?? [])[index],
                languageCode: languageCode,
              ),
              style: labelLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 3,
            child: _buildWeatherInfo(weatherData, index, labelLarge),
          ),
          const Gap(AppConstants.spacingS),
          _buildTemperatureRange(weatherData, index, statusData, labelLarge),
        ],
      ),
    ),
  );

  /// Displays the weather icon and description for the day at [index].
  Widget _buildWeatherInfo(
    SavedPlace weatherData,
    int index,
    TextStyle? labelLarge,
  ) {
    final statusWeather = ref.watch(statusWeatherProvider);
    final weatherCode = _anchor.weatherCode(weatherData, index);
    final imagePath = _anchor.previewImagePath(
      statusWeather,
      weatherData,
      index,
    );
    if (weatherCode == null || imagePath == null) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: Image.asset(
            imagePath,
            fit: BoxFit.contain,
            cacheWidth: imageCachePixels(context, 28),
            cacheHeight: imageCachePixels(context, 28),
          ),
        ),
        const Gap(AppConstants.spacingS),
        Expanded(
          child: Text(
            statusWeather.getText(weatherCode),
            style: labelLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Displays the formatted high and low temperatures for the day at [index].
  Widget _buildTemperatureRange(
    SavedPlace weatherData,
    int index,
    StatusData statusData,
    TextStyle? labelLarge,
  ) {
    final text =
        '${statusData.getDegree((weatherData.temperature2MMax ?? [])[index])}'
        ' / '
        '${statusData.getDegree((weatherData.temperature2MMin ?? [])[index])}';
    return Text(
      text,
      style: labelLarge,
      maxLines: 1,
      softWrap: false,
      textAlign: TextAlign.end,
    );
  }

  /// Builds the tappable footer that opens the full daily forecast list.
  Widget _buildMoreInfoButton(BuildContext context) => InkWell(
    borderRadius: _inkWellBorderRadius,
    onTap: widget.onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingS),
      child: Text(
        'weatherMore'.tr,
        style: Theme.of(context).textTheme.titleMedium,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}
