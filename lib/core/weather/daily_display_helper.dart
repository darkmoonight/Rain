import 'package:rain/core/i18n/locale_format_helper.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/domain/entities/entities.dart';

/// Preview rows use [StatusWeather.getImage7Day]; the 12-day list uses [StatusWeather.getImageNowDaily].
class DailyDisplayHelper {
  DailyDisplayHelper._();

  static int? dailyWeatherCode(SavedPlace card, int listIndex) =>
      card.weathercodeDaily?[listIndex];

  static String? previewImagePath({
    required StatusWeather statusWeather,
    required SavedPlace card,
    required int listIndex,
  }) {
    final code = dailyWeatherCode(card, listIndex);
    if (code == null) return null;
    return statusWeather.getImage7Day(code);
  }

  static int dailyCardInitialHour({
    required int dayIndex,
    required int hourIndex,
    required int listIndex,
  }) => listIndex == dayIndex ? hourWithinDay(dayIndex, hourIndex) : 0;

  static int hourWithinDay(int dayIndex, int hourIndex) =>
      (hourIndex - dayIndex * 24).clamp(0, 23);

  static String previewDayLabel({
    required int listIndex,
    required int dayIndex,
    required DateTime date,
    required String languageCode,
  }) {
    switch (listIndex - dayIndex) {
      case 0:
        return 'today'.tr;
      case 1:
        return 'tomorrow'.tr;
      default:
        return LocaleFormatHelper.weekdayName(date, languageCode);
    }
  }
}
