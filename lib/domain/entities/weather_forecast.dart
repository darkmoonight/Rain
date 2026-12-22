import 'package:freezed_annotation/freezed_annotation.dart';

part 'weather_forecast.freezed.dart';

@freezed
abstract class WeatherForecast with _$WeatherForecast {
  const WeatherForecast._();

  const factory WeatherForecast({
    List<String>? time,
    List<int>? weathercode,
    List<double>? temperature2M,
    List<double?>? apparentTemperature,
    List<int?>? relativehumidity2M,
    List<double?>? precipitation,
    List<double?>? rain,
    List<double?>? surfacePressure,
    List<double?>? visibility,
    List<double?>? evapotranspiration,
    List<double?>? windspeed10M,
    List<int?>? winddirection10M,
    List<double?>? windgusts10M,
    List<int?>? cloudcover,
    List<double?>? uvIndex,
    List<double?>? dewpoint2M,
    List<int?>? precipitationProbability,
    List<double?>? shortwaveRadiation,
    List<double?>? europeanAqi,
    List<double?>? usAqi,
    List<double?>? pm25,
    List<double?>? pm10,
    List<double?>? ozone,
    List<double?>? co,
    List<double?>? no2,
    List<double?>? so2,
    List<DateTime>? timeDaily,
    List<int?>? weathercodeDaily,
    List<double?>? temperature2MMax,
    List<double?>? temperature2MMin,
    List<double?>? apparentTemperatureMax,
    List<double?>? apparentTemperatureMin,
    List<String>? sunrise,
    List<String>? sunset,
    List<String>? moonrise,
    List<String>? moonset,
    List<double?>? moonPhase,
    List<double?>? precipitationSum,
    List<int?>? precipitationProbabilityMax,
    List<double?>? windspeed10MMax,
    List<double?>? windgusts10MMax,
    List<double?>? uvIndexMax,
    List<double?>? rainSum,
    List<int?>? winddirection10MDominant,
    String? timezone,
    int? utcOffsetSeconds,
    int? clockSkewSeconds,
    DateTime? timestamp,
  }) = _WeatherForecast;

  bool get hasSeriesData =>
      time != null &&
      time!.isNotEmpty &&
      timeDaily != null &&
      timeDaily!.isNotEmpty;

  bool get hasConsistentHourly {
    final times = time;
    final codes = weathercode;
    final temps = temperature2M;
    if (times == null || codes == null || temps == null) return false;
    if (times.isEmpty) return false;
    return codes.length == times.length && temps.length == times.length;
  }

  bool get hasConsistentDaily {
    final days = timeDaily;
    final rises = sunrise;
    final sets = sunset;
    if (days == null || rises == null || sets == null) return false;
    if (days.isEmpty) return false;
    if (rises.length != days.length || sets.length != days.length) return false;
    final maxes = temperature2MMax;
    final mins = temperature2MMin;
    if (maxes != null && maxes.length != days.length) return false;
    if (mins != null && mins.length != days.length) return false;
    return true;
  }

  bool get hasDisplayableForecast =>
      hasSeriesData &&
      hasConsistentHourly &&
      hasConsistentDaily &&
      sunrise != null &&
      sunset != null &&
      temperature2M != null &&
      temperature2M!.isNotEmpty &&
      temperature2MMax != null &&
      temperature2MMax!.isNotEmpty &&
      temperature2MMin != null &&
      temperature2MMin!.isNotEmpty &&
      weathercode != null &&
      weathercode!.isNotEmpty;

  ({double max, double min})? dailyTempRangeAt(int dayIndex) {
    final maxList = temperature2MMax;
    final minList = temperature2MMin;
    if (maxList == null || minList == null) return null;
    if (dayIndex < 0 ||
        dayIndex >= maxList.length ||
        dayIndex >= minList.length) {
      return null;
    }
    final max = maxList[dayIndex];
    final min = minList[dayIndex];
    if (max == null || min == null) return null;
    return (max: max, min: min);
  }
}
