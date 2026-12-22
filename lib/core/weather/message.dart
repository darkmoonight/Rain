import 'package:rain/i18n/tr.dart';

class Message {
  String getPressure(int? pressure) => _pressureLevel(pressure);

  String getUvIndex(int? uvIndex) => _uvLevel(uvIndex);

  String getDirection(int? direction) => _compassDirection(direction);

  String helpApparentTemperatureMin() =>
      _help('metricHelpApparentTemperatureMin');

  String helpApparentTemperatureMax() =>
      _help('metricHelpApparentTemperatureMax');

  String helpUvIndex(int? uvIndex) =>
      _withLevel(getUvIndex(uvIndex), _help('metricHelpUvIndex'));

  String helpDirection(int? direction) =>
      _withLevel(getDirection(direction), _help('metricHelpDirection'));

  String helpWind() => _help('metricHelpWind');

  String helpWindGusts() => _help('metricHelpWindGusts');

  String helpPrecipitationProbability() =>
      _help('metricHelpPrecipitationProbability');

  String helpRain() => _help('metricHelpRain');

  String helpPrecipitation() => _help('metricHelpPrecipitation');

  String helpDewpoint() => _help('metricHelpDewpoint');

  String helpFeels() => _help('metricHelpFeels');

  String helpVisibility() => _help('metricHelpVisibility');

  String helpEvaporation() => _help('metricHelpEvaporation');

  String helpHumidity() => _help('metricHelpHumidity');

  String helpCloudcover() => _help('metricHelpCloudcover');

  String helpPressure(int? pressure) =>
      _withLevel(getPressure(pressure), _help('metricHelpPressure'));

  String helpShortwaveRadiation() => _help('metricHelpShortwaveRadiation');

  String _help(String key) => key.tr;

  String _withLevel(String level, String help) {
    if (level.isEmpty) return help;
    return '$level\n$help';
  }

  String _pressureLevel(int? pressure) {
    if (pressure == null) return '';

    if (pressure < 1000) {
      return 'low'.tr;
    }
    if (pressure > 1020) {
      return 'high'.tr;
    }
    return 'normal'.tr;
  }

  String _uvLevel(int? uvIndex) {
    if (uvIndex == null) return '';

    if (uvIndex < 3) return 'uvLow'.tr;
    if (uvIndex < 6) return 'uvAverage'.tr;
    if (uvIndex < 8) return 'uvHigh'.tr;
    if (uvIndex < 11) return 'uvVeryHigh'.tr;
    return 'uvExtreme'.tr;
  }

  String _compassDirection(int? direction) {
    if (direction == null) return '';

    if (direction >= 337.5 || direction < 22.5) return 'north'.tr;
    if (direction < 67.5) return 'northeast'.tr;
    if (direction < 112.5) return 'east'.tr;
    if (direction < 157.5) return 'southeast'.tr;
    if (direction < 202.5) return 'south'.tr;
    if (direction < 247.5) return 'southwest'.tr;
    if (direction < 292.5) return 'west'.tr;
    return 'northwest'.tr;
  }
}
