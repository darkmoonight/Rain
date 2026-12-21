import 'package:material_ui/material_ui.dart';
import 'package:rain/core/i18n/locale_format_helper.dart';
import 'package:rain/core/utils/image_cache_size.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/core/weather/time_index_helper.dart';

/// Single hour column in the horizontal hourly forecast strip.
class Hourly extends StatelessWidget {
  const Hourly({
    super.key,
    required this.time,
    required this.weather,
    required this.degree,
    required this.timeDay,
    required this.timeNight,
    required this.statusData,
    required this.statusWeather,
    required this.locale,
  });

  final String time;
  final String timeDay;
  final String timeNight;
  final int weather;
  final double degree;
  final StatusData statusData;
  final StatusWeather statusWeather;
  final Locale locale;

  /// Builds the time, icon, and temperature column for one forecast hour.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildTimeText(textTheme),
        _buildWeatherImage(),
        _buildTemperatureText(textTheme),
      ],
    );
  }

  /// Displays the formatted hour and weekday abbreviation for [time].
  Widget _buildTimeText(TextTheme textTheme) {
    final date = TimeIndexHelper.parseForecastDate(time);

    return Column(
      children: [
        Text(statusData.getTimeFormat(time), style: textTheme.labelLarge),
        Text(
          LocaleFormatHelper.weekdayAbbrev(date, locale.languageCode),
          style: textTheme.labelLarge?.copyWith(
            color: textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }

  /// Renders the weather icon for this hour using [statusWeather].
  Widget _buildWeatherImage() => Builder(
    builder: (context) => Image.asset(
      statusWeather.getImageToday(weather, time, timeDay, timeNight),
      width: 96 / 3,
      height: 96 / 3,
      cacheWidth: imageCachePixels(context, 96 / 3),
      cacheHeight: imageCachePixels(context, 96 / 3),
    ),
  );

  /// Displays the formatted temperature for this hour.
  Widget _buildTemperatureText(TextTheme textTheme) => Text(
    statusData.getDegree(degree),
    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  );
}
