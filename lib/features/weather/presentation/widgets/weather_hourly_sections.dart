import 'package:material_ui/material_ui.dart';
import 'package:rain/features/weather/presentation/widgets/air_quality/air_quality_card.dart';
import 'package:rain/features/weather/presentation/widgets/desc/desc_container.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/domain/entities/entities.dart';

class WeatherHourlySections extends StatelessWidget {
  const WeatherHourlySections({
    super.key,
    required this.weatherCard,
    required this.hourIndex,
    required this.aqiStandard,
    this.hourlyVariablesExpanded = false,
    this.showAirQuality = true,
    this.showHourlyVariables = true,
  });

  final SavedPlace weatherCard;
  final int hourIndex;
  final String aqiStandard;
  final bool hourlyVariablesExpanded;
  final bool showAirQuality;
  final bool showHourlyVariables;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (showAirQuality)
        AirQualityCard(
          key: const ValueKey('aqi'),
          weatherCard: weatherCard,
          hourIndex: hourIndex,
          aqiStandard: aqiStandard,
        ),
      if (showHourlyVariables)
        DescContainer.fromHourlySlot(
          key: const ValueKey('hourly-vars'),
          card: weatherCard,
          hourIndex: hourIndex,
          initiallyExpanded: hourlyVariablesExpanded,
          title: 'hourlyVariables'.tr,
        ),
    ],
  );
}
