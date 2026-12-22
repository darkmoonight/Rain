import 'package:rain/domain/entities/app_settings.dart';

class UnitConverter {
  const UnitConverter._();

  static const double kphToMsFactor = 5 / 18;
  static const double hpaToMmHgFactor = 3 / 4;

  static double celsiusToFahrenheit(num celsius) => celsius * 9 / 5 + 32;

  static double kphToMph(num kph) => kph * 0.621371;

  static double kphToMs(num kph) => kph * kphToMsFactor;

  static double mmToInch(num mm) => mm / 25.4;

  static double metersToKm(num meters) => meters / 1000;

  static double metersToMiles(num meters) => meters / 1609.344;

  static double hpaToMmHg(num hpa) => hpa * hpaToMmHgFactor;

  static num? parseValue(dynamic value) {
    if (value == null) return null;
    if (value is num) return value;
    return num.tryParse('$value');
  }

  static num? convertTemperature(dynamic celsius, AppSettings settings) {
    final value = parseValue(celsius);
    if (value == null) return null;

    final converted = settings.degrees == 'fahrenheit'
        ? celsiusToFahrenheit(value)
        : value.toDouble();

    return settings.roundDegree ? converted.round() : converted;
  }

  static String? formatWindSpeed(num? kph, AppSettings settings) {
    if (kph == null) return null;

    if (settings.wind == 'mph' || settings.measurements == 'imperial') {
      return '${kphToMph(kph).round()}';
    }
    if (settings.wind == 'm/s') {
      return kphToMs(kph).toStringAsFixed(1);
    }
    return '${kph.round()}';
  }

  static String windSpeedUnitKey(AppSettings settings) {
    if (settings.wind == 'mph' || settings.measurements == 'imperial') {
      return 'mph';
    }
    if (settings.wind == 'm/s') return 'm/s';
    return 'kph';
  }

  static String? formatPressure(num? hpa, AppSettings settings) {
    if (hpa == null) return null;

    if (settings.pressure == 'mmHg') {
      return hpaToMmHg(hpa).toStringAsFixed(1);
    }
    return '${hpa.round()}';
  }

  static String pressureUnitKey(AppSettings settings) =>
      settings.pressure == 'mmHg' ? 'mmHg' : 'hPa';

  static String? formatVisibility(num? meters, AppSettings settings) {
    if (meters == null) return null;

    if (settings.measurements == 'imperial') {
      final miles = metersToMiles(meters);
      return miles >= 1 ? '${miles.round()}' : miles.toStringAsFixed(2);
    }

    final km = metersToKm(meters);
    return km >= 1 ? '${km.round()}' : km.toStringAsFixed(2);
  }

  static String visibilityUnitKey(AppSettings settings) =>
      settings.measurements == 'imperial' ? 'mi' : 'km';

  static String? formatPrecipitation(num? mm, AppSettings settings) {
    if (mm == null) return null;

    if (settings.measurements == 'imperial') {
      return mmToInch(mm).toStringAsFixed(2);
    }
    return '$mm';
  }

  static String precipitationUnitKey(AppSettings settings) =>
      settings.measurements == 'imperial' ? 'inch' : 'mm';

  static String temperatureSuffix(AppSettings settings) =>
      settings.degrees == 'fahrenheit' ? '°F' : '°C';
}
