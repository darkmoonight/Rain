import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/image_cache_size.dart';
import 'package:rain/core/i18n/locale_format_helper.dart';
import 'package:rain/core/theme/theme_text.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/settings/app_settings_notifier.dart';

/// Summary row for one day in the extended daily forecast list.
class DailyCard extends ConsumerStatefulWidget {
  const DailyCard({
    super.key,
    required this.timeDaily,
    required this.weathercodeDaily,
    required this.temperature2MMax,
    required this.temperature2MMin,
    this.margin = const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
  });

  final DateTime timeDaily;
  final int? weathercodeDaily;
  final double? temperature2MMax;
  final double? temperature2MMin;

  /// Outer card margin.
  final EdgeInsetsGeometry margin;

  /// Creates the [ConsumerState] for [DailyCard].
  @override
  ConsumerState<DailyCard> createState() => _DailyCardState();
}

/// Manages locale-aware rendering for a single [DailyCard] row.
class _DailyCardState extends ConsumerState<DailyCard> {
  late Locale _locale;

  /// Builds the daily summary card or an empty placeholder when the weather code is missing.
  @override
  Widget build(BuildContext context) {
    _locale = ref.watch(localeProvider);
    final statusWeather = ref.watch(statusWeatherProvider);
    final statusData = ref.watch(statusDataProvider);
    if (widget.weathercodeDaily == null) {
      return Container();
    }

    return Card(
      margin: widget.margin,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        child: Row(
          spacing: 5,
          children: [
            _buildTemperatureInfo(context, statusData, statusWeather),
            _buildWeatherImage(statusWeather),
          ],
        ),
      ),
    );
  }

  /// Builds the temperature, date, and description column for this day.
  Widget _buildTemperatureInfo(
    BuildContext context,
    StatusData statusData,
    StatusWeather statusWeather,
  ) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        Text(
          '${statusData.getDegree(widget.temperature2MMax)} / ${statusData.getDegree(widget.temperature2MMin)}',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        _buildDateText(context),
        _buildWeatherDescription(context, statusWeather),
      ],
    ),
  );

  /// Formats and displays the localized date for [timeDaily].
  Widget _buildDateText(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      LocaleFormatHelper.fullDateWithWeekday(
        widget.timeDaily,
        _locale.languageCode,
      ),
      style: ThemeText.muted(
        theme,
        theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w400),
      ),
    );
  }

  /// Displays the localized weather description for this day.
  Widget _buildWeatherDescription(
    BuildContext context,
    StatusWeather statusWeather,
  ) {
    final theme = Theme.of(context);
    return Text(
      statusWeather.getText(widget.weathercodeDaily),
      style: ThemeText.muted(
        theme,
        theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w400),
      ),
    );
  }

  /// Large list icons ([StatusWeather.getImageNowDaily], not preview day/night assets).
  Widget _buildWeatherImage(StatusWeather statusWeather) => Image.asset(
    statusWeather.getImageNowDaily(widget.weathercodeDaily),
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
  );
}
