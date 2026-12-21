import 'package:rain/core/weather/location_timezone_helper.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/data/models/weather_api.dart';

/// Maps Open-Meteo API responses to local Isar cache models.
class WeatherMapper {
  /// Defensive copy so Isar models do not share list identity with freezed API objects.
  static List<T>? _copyList<T>(List<T>? list) => list?.toList(growable: false);

  static List<String>? _copyMoonTimes(List<String?>? list) =>
      list?.map((value) => value ?? '').toList(growable: false);

  /// Converts API forecast data into the main weather cache shape.
  static MainWeatherCache toMainWeatherCache(
    WeatherDataApi weatherData, {
    int clockSkewSeconds = 0,
    double? lat,
    double? lon,
  }) {
    final hourly = weatherData.hourly;
    final daily = weatherData.daily;
    return MainWeatherCache(
      time: _copyList(hourly.time),
      temperature2M: _copyList(hourly.temperature2M),
      relativehumidity2M: _copyList(hourly.relativeHumidity2M),
      apparentTemperature: _copyList(hourly.apparentTemperature),
      precipitation: _copyList(hourly.precipitation),
      rain: _copyList(hourly.rain),
      weathercode: _copyList(hourly.weatherCode),
      surfacePressure: _copyList(hourly.surfacePressure),
      visibility: _copyList(hourly.visibility),
      evapotranspiration: _copyList(hourly.evapotranspiration),
      windspeed10M: _copyList(hourly.windSpeed10M),
      winddirection10M: _copyList(hourly.windDirection10M),
      windgusts10M: _copyList(hourly.windGusts10M),
      cloudcover: _copyList(hourly.cloudCover),
      uvIndex: _copyList(hourly.uvIndex),
      dewpoint2M: _copyList(hourly.dewpoint2M),
      precipitationProbability: _copyList(hourly.precipitationProbability),
      shortwaveRadiation: _copyList(hourly.shortwaveRadiation),
      timeDaily: _copyList(daily.time),
      weathercodeDaily: _copyList(daily.weatherCode),
      temperature2MMax: _copyList(daily.temperature2MMax),
      temperature2MMin: _copyList(daily.temperature2MMin),
      apparentTemperatureMax: _copyList(daily.apparentTemperatureMax),
      apparentTemperatureMin: _copyList(daily.apparentTemperatureMin),
      sunrise: _copyList(daily.sunrise),
      sunset: _copyList(daily.sunset),
      moonrise: _copyMoonTimes(daily.moonrise),
      moonset: _copyMoonTimes(daily.moonset),
      moonPhase: _copyList(daily.moonPhase),
      precipitationSum: _copyList(daily.precipitationSum),
      precipitationProbabilityMax: _copyList(daily.precipitationProbabilityMax),
      windspeed10MMax: _copyList(daily.windSpeed10MMax),
      windgusts10MMax: _copyList(daily.windGusts10MMax),
      uvIndexMax: _copyList(daily.uvIndexMax),
      rainSum: _copyList(daily.rainSum),
      winddirection10MDominant: _copyList(daily.windDirection10MDominant),
      timezone: LocationTimezoneHelper.resolve(
        cached: weatherData.timezone,
        lat: lat,
        lon: lon,
      ),
      utcOffsetSeconds: weatherData.utcOffsetSeconds,
      clockSkewSeconds: clockSkewSeconds,
      timestamp: DateTime.now(),
    );
  }

  /// Converts API forecast data into a city weather card with location fields.
  static WeatherCard toWeatherCard(
    WeatherDataApi weatherData,
    double lat,
    double lon,
    String city,
    String district, {
    int clockSkewSeconds = 0,
  }) {
    final hourly = weatherData.hourly;
    final daily = weatherData.daily;
    return WeatherCard(
      time: _copyList(hourly.time),
      temperature2M: _copyList(hourly.temperature2M),
      relativehumidity2M: _copyList(hourly.relativeHumidity2M),
      apparentTemperature: _copyList(hourly.apparentTemperature),
      precipitation: _copyList(hourly.precipitation),
      rain: _copyList(hourly.rain),
      weathercode: _copyList(hourly.weatherCode),
      surfacePressure: _copyList(hourly.surfacePressure),
      visibility: _copyList(hourly.visibility),
      evapotranspiration: _copyList(hourly.evapotranspiration),
      windspeed10M: _copyList(hourly.windSpeed10M),
      winddirection10M: _copyList(hourly.windDirection10M),
      windgusts10M: _copyList(hourly.windGusts10M),
      cloudcover: _copyList(hourly.cloudCover),
      uvIndex: _copyList(hourly.uvIndex),
      dewpoint2M: _copyList(hourly.dewpoint2M),
      precipitationProbability: _copyList(hourly.precipitationProbability),
      shortwaveRadiation: _copyList(hourly.shortwaveRadiation),
      timeDaily: _copyList(daily.time),
      weathercodeDaily: _copyList(daily.weatherCode),
      temperature2MMax: _copyList(daily.temperature2MMax),
      temperature2MMin: _copyList(daily.temperature2MMin),
      apparentTemperatureMax: _copyList(daily.apparentTemperatureMax),
      apparentTemperatureMin: _copyList(daily.apparentTemperatureMin),
      sunrise: _copyList(daily.sunrise),
      sunset: _copyList(daily.sunset),
      moonrise: _copyMoonTimes(daily.moonrise),
      moonset: _copyMoonTimes(daily.moonset),
      moonPhase: _copyList(daily.moonPhase),
      precipitationSum: _copyList(daily.precipitationSum),
      precipitationProbabilityMax: _copyList(daily.precipitationProbabilityMax),
      windspeed10MMax: _copyList(daily.windSpeed10MMax),
      windgusts10MMax: _copyList(daily.windGusts10MMax),
      uvIndexMax: _copyList(daily.uvIndexMax),
      rainSum: _copyList(daily.rainSum),
      winddirection10MDominant: _copyList(daily.windDirection10MDominant),
      lat: lat,
      lon: lon,
      city: city,
      district: district,
      timezone: LocationTimezoneHelper.resolve(
        cached: weatherData.timezone,
        lat: lat,
        lon: lon,
      ),
      utcOffsetSeconds: weatherData.utcOffsetSeconds,
      clockSkewSeconds: clockSkewSeconds,
      timestamp: DateTime.now(),
    );
  }
}
