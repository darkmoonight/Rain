import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rain/domain/aqi_series.dart';
import 'package:rain/domain/entities/geo_place.dart';
import 'package:rain/domain/entities/weather_forecast.dart';

part 'saved_place.freezed.dart';

/// [id] is null until the card is stored.
@freezed
abstract class SavedPlace with _$SavedPlace {
  const SavedPlace._();

  const factory SavedPlace({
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
    double? lat,
    double? lon,
    String? city,
    String? district,
    int? index,
    int? id,
  }) = _SavedPlace;

  factory SavedPlace.fromForecast(
    WeatherForecast forecast, {
    double? lat,
    double? lon,
    String? city,
    String? district,
  }) => SavedPlace(
    time: forecast.time,
    weathercode: forecast.weathercode,
    temperature2M: forecast.temperature2M,
    apparentTemperature: forecast.apparentTemperature,
    relativehumidity2M: forecast.relativehumidity2M,
    precipitation: forecast.precipitation,
    rain: forecast.rain,
    surfacePressure: forecast.surfacePressure,
    visibility: forecast.visibility,
    evapotranspiration: forecast.evapotranspiration,
    windspeed10M: forecast.windspeed10M,
    winddirection10M: forecast.winddirection10M,
    windgusts10M: forecast.windgusts10M,
    cloudcover: forecast.cloudcover,
    uvIndex: forecast.uvIndex,
    dewpoint2M: forecast.dewpoint2M,
    precipitationProbability: forecast.precipitationProbability,
    shortwaveRadiation: forecast.shortwaveRadiation,
    europeanAqi: forecast.europeanAqi,
    usAqi: forecast.usAqi,
    pm25: forecast.pm25,
    pm10: forecast.pm10,
    ozone: forecast.ozone,
    co: forecast.co,
    no2: forecast.no2,
    so2: forecast.so2,
    timeDaily: forecast.timeDaily,
    weathercodeDaily: forecast.weathercodeDaily,
    temperature2MMax: forecast.temperature2MMax,
    temperature2MMin: forecast.temperature2MMin,
    apparentTemperatureMax: forecast.apparentTemperatureMax,
    apparentTemperatureMin: forecast.apparentTemperatureMin,
    sunrise: forecast.sunrise,
    sunset: forecast.sunset,
    moonrise: forecast.moonrise,
    moonset: forecast.moonset,
    moonPhase: forecast.moonPhase,
    precipitationSum: forecast.precipitationSum,
    precipitationProbabilityMax: forecast.precipitationProbabilityMax,
    windspeed10MMax: forecast.windspeed10MMax,
    windgusts10MMax: forecast.windgusts10MMax,
    uvIndexMax: forecast.uvIndexMax,
    rainSum: forecast.rainSum,
    winddirection10MDominant: forecast.winddirection10MDominant,
    timezone: forecast.timezone,
    utcOffsetSeconds: forecast.utcOffsetSeconds,
    clockSkewSeconds: forecast.clockSkewSeconds,
    timestamp: forecast.timestamp,
    lat: lat,
    lon: lon,
    city: city,
    district: district,
  );

  factory SavedPlace.fromForecastAndPlace(
    WeatherForecast forecast,
    GeoPlace location,
  ) => SavedPlace.fromForecast(
    forecast,
    lat: location.lat,
    lon: location.lon,
    city: location.city,
    district: location.district,
  );

  WeatherForecast toForecast() => WeatherForecast(
    time: time,
    weathercode: weathercode,
    temperature2M: temperature2M,
    apparentTemperature: apparentTemperature,
    relativehumidity2M: relativehumidity2M,
    precipitation: precipitation,
    rain: rain,
    surfacePressure: surfacePressure,
    visibility: visibility,
    evapotranspiration: evapotranspiration,
    windspeed10M: windspeed10M,
    winddirection10M: winddirection10M,
    windgusts10M: windgusts10M,
    cloudcover: cloudcover,
    uvIndex: uvIndex,
    dewpoint2M: dewpoint2M,
    precipitationProbability: precipitationProbability,
    shortwaveRadiation: shortwaveRadiation,
    europeanAqi: europeanAqi,
    usAqi: usAqi,
    pm25: pm25,
    pm10: pm10,
    ozone: ozone,
    co: co,
    no2: no2,
    so2: so2,
    timeDaily: timeDaily,
    weathercodeDaily: weathercodeDaily,
    temperature2MMax: temperature2MMax,
    temperature2MMin: temperature2MMin,
    apparentTemperatureMax: apparentTemperatureMax,
    apparentTemperatureMin: apparentTemperatureMin,
    sunrise: sunrise,
    sunset: sunset,
    moonrise: moonrise,
    moonset: moonset,
    moonPhase: moonPhase,
    precipitationSum: precipitationSum,
    precipitationProbabilityMax: precipitationProbabilityMax,
    windspeed10MMax: windspeed10MMax,
    windgusts10MMax: windgusts10MMax,
    uvIndexMax: uvIndexMax,
    rainSum: rainSum,
    winddirection10MDominant: winddirection10MDominant,
    timezone: timezone,
    utcOffsetSeconds: utcOffsetSeconds,
    clockSkewSeconds: clockSkewSeconds,
    timestamp: timestamp,
  );

  /// Keeps existing AQI when [source] has no air-quality series.
  SavedPlace mergeForecast(SavedPlace source) {
    final merged = SavedPlace.fromForecast(
      source.toForecast(),
      lat: lat,
      lon: lon,
      city: city,
      district: district,
    ).copyWith(id: id, index: index);
    return AqiSeries.preservePlace(merged, this);
  }

  String get displayLabel {
    final c = city?.trim();
    if (c != null && c.isNotEmpty) return c;
    return district?.trim() ?? '';
  }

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

  bool get isTileReady =>
      hasConsistentHourly &&
      hasConsistentDaily &&
      sunrise != null &&
      sunset != null &&
      city != null &&
      timezone != null &&
      lat != null &&
      lon != null;
}
