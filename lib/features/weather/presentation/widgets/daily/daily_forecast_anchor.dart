import 'package:material_ui/material_ui.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/core/weather/daily_display_helper.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/weather/presentation/widgets/daily/daily_card_info.dart';

class DailyForecastAnchor {
  const DailyForecastAnchor({required this.dayIndex, required this.hourIndex});

  final int dayIndex;
  final int hourIndex;

  int? weatherCode(SavedPlace card, int listIndex) =>
      DailyDisplayHelper.dailyWeatherCode(card, listIndex);

  String? previewImagePath(
    StatusWeather statusWeather,
    SavedPlace card,
    int listIndex,
  ) => DailyDisplayHelper.previewImagePath(
    statusWeather: statusWeather,
    card: card,
    listIndex: listIndex,
  );

  int detailInitialHour(int listIndex) =>
      DailyDisplayHelper.dailyCardInitialHour(
        dayIndex: dayIndex,
        hourIndex: hourIndex,
        listIndex: listIndex,
      );

  void openDetail(BuildContext context, SavedPlace card, int listIndex) {
    NavigationHelper.toDownToUp(
      context,
      () => DailyCardInfo(
        weatherData: card,
        index: listIndex,
        initialHourOfDay: detailInitialHour(listIndex),
      ),
    );
  }
}
