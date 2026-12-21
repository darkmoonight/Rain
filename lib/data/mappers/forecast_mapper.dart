import 'package:isar_community/isar.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/entities.dart';

/// Maps a persisted main-weather cache row to a domain forecast.
WeatherForecast forecastToDomain(MainWeatherCache c) => WeatherForecast(
  time: c.time,
  weathercode: c.weathercode,
  temperature2M: c.temperature2M,
  apparentTemperature: c.apparentTemperature,
  relativehumidity2M: c.relativehumidity2M,
  precipitation: c.precipitation,
  rain: c.rain,
  surfacePressure: c.surfacePressure,
  visibility: c.visibility,
  evapotranspiration: c.evapotranspiration,
  windspeed10M: c.windspeed10M,
  winddirection10M: c.winddirection10M,
  windgusts10M: c.windgusts10M,
  cloudcover: c.cloudcover,
  uvIndex: c.uvIndex,
  dewpoint2M: c.dewpoint2M,
  precipitationProbability: c.precipitationProbability,
  shortwaveRadiation: c.shortwaveRadiation,
  europeanAqi: c.europeanAqi,
  usAqi: c.usAqi,
  pm25: c.pm25,
  pm10: c.pm10,
  ozone: c.ozone,
  co: c.co,
  no2: c.no2,
  so2: c.so2,
  timeDaily: c.timeDaily,
  weathercodeDaily: c.weathercodeDaily,
  temperature2MMax: c.temperature2MMax,
  temperature2MMin: c.temperature2MMin,
  apparentTemperatureMax: c.apparentTemperatureMax,
  apparentTemperatureMin: c.apparentTemperatureMin,
  sunrise: c.sunrise,
  sunset: c.sunset,
  moonrise: c.moonrise,
  moonset: c.moonset,
  moonPhase: c.moonPhase,
  precipitationSum: c.precipitationSum,
  precipitationProbabilityMax: c.precipitationProbabilityMax,
  windspeed10MMax: c.windspeed10MMax,
  windgusts10MMax: c.windgusts10MMax,
  uvIndexMax: c.uvIndexMax,
  rainSum: c.rainSum,
  winddirection10MDominant: c.winddirection10MDominant,
  timezone: c.timezone,
  utcOffsetSeconds: c.utcOffsetSeconds,
  clockSkewSeconds: c.clockSkewSeconds,
  timestamp: c.timestamp,
);

/// Builds an Isar main-weather cache row from a domain forecast.
MainWeatherCache forecastToIsar(
  WeatherForecast e, {
  MainWeatherCache? existing,
}) {
  final c = existing ?? MainWeatherCache();
  c.time = e.time;
  c.weathercode = e.weathercode;
  c.temperature2M = e.temperature2M;
  c.apparentTemperature = e.apparentTemperature;
  c.relativehumidity2M = e.relativehumidity2M;
  c.precipitation = e.precipitation;
  c.rain = e.rain;
  c.surfacePressure = e.surfacePressure;
  c.visibility = e.visibility;
  c.evapotranspiration = e.evapotranspiration;
  c.windspeed10M = e.windspeed10M;
  c.winddirection10M = e.winddirection10M;
  c.windgusts10M = e.windgusts10M;
  c.cloudcover = e.cloudcover;
  c.uvIndex = e.uvIndex;
  c.dewpoint2M = e.dewpoint2M;
  c.precipitationProbability = e.precipitationProbability;
  c.shortwaveRadiation = e.shortwaveRadiation;
  c.europeanAqi = e.europeanAqi;
  c.usAqi = e.usAqi;
  c.pm25 = e.pm25;
  c.pm10 = e.pm10;
  c.ozone = e.ozone;
  c.co = e.co;
  c.no2 = e.no2;
  c.so2 = e.so2;
  c.timeDaily = e.timeDaily;
  c.weathercodeDaily = e.weathercodeDaily;
  c.temperature2MMax = e.temperature2MMax;
  c.temperature2MMin = e.temperature2MMin;
  c.apparentTemperatureMax = e.apparentTemperatureMax;
  c.apparentTemperatureMin = e.apparentTemperatureMin;
  c.sunrise = e.sunrise;
  c.sunset = e.sunset;
  c.moonrise = e.moonrise;
  c.moonset = e.moonset;
  c.moonPhase = e.moonPhase;
  c.precipitationSum = e.precipitationSum;
  c.precipitationProbabilityMax = e.precipitationProbabilityMax;
  c.windspeed10MMax = e.windspeed10MMax;
  c.windgusts10MMax = e.windgusts10MMax;
  c.uvIndexMax = e.uvIndexMax;
  c.rainSum = e.rainSum;
  c.winddirection10MDominant = e.winddirection10MDominant;
  c.timezone = e.timezone;
  c.utcOffsetSeconds = e.utcOffsetSeconds;
  c.clockSkewSeconds = e.clockSkewSeconds;
  c.timestamp = e.timestamp;
  return c;
}

/// Maps a persisted weather card to a domain saved place.
SavedPlace cardToDomain(WeatherCard c) => SavedPlace(
  time: c.time,
  weathercode: c.weathercode,
  temperature2M: c.temperature2M,
  apparentTemperature: c.apparentTemperature,
  relativehumidity2M: c.relativehumidity2M,
  precipitation: c.precipitation,
  rain: c.rain,
  surfacePressure: c.surfacePressure,
  visibility: c.visibility,
  evapotranspiration: c.evapotranspiration,
  windspeed10M: c.windspeed10M,
  winddirection10M: c.winddirection10M,
  windgusts10M: c.windgusts10M,
  cloudcover: c.cloudcover,
  uvIndex: c.uvIndex,
  dewpoint2M: c.dewpoint2M,
  precipitationProbability: c.precipitationProbability,
  shortwaveRadiation: c.shortwaveRadiation,
  europeanAqi: c.europeanAqi,
  usAqi: c.usAqi,
  pm25: c.pm25,
  pm10: c.pm10,
  ozone: c.ozone,
  co: c.co,
  no2: c.no2,
  so2: c.so2,
  timeDaily: c.timeDaily,
  weathercodeDaily: c.weathercodeDaily,
  temperature2MMax: c.temperature2MMax,
  temperature2MMin: c.temperature2MMin,
  apparentTemperatureMax: c.apparentTemperatureMax,
  apparentTemperatureMin: c.apparentTemperatureMin,
  sunrise: c.sunrise,
  sunset: c.sunset,
  moonrise: c.moonrise,
  moonset: c.moonset,
  moonPhase: c.moonPhase,
  precipitationSum: c.precipitationSum,
  precipitationProbabilityMax: c.precipitationProbabilityMax,
  windspeed10MMax: c.windspeed10MMax,
  windgusts10MMax: c.windgusts10MMax,
  uvIndexMax: c.uvIndexMax,
  rainSum: c.rainSum,
  winddirection10MDominant: c.winddirection10MDominant,
  timezone: c.timezone,
  utcOffsetSeconds: c.utcOffsetSeconds,
  clockSkewSeconds: c.clockSkewSeconds,
  timestamp: c.timestamp,
  lat: c.lat,
  lon: c.lon,
  city: c.city,
  district: c.district,
  index: c.index,
  id: c.id == Isar.autoIncrement ? null : c.id,
);

/// Builds an Isar weather card from a domain saved place.
WeatherCard cardToIsar(SavedPlace e, {WeatherCard? existing}) {
  final c = existing ?? WeatherCard();
  c.time = e.time;
  c.weathercode = e.weathercode;
  c.temperature2M = e.temperature2M;
  c.apparentTemperature = e.apparentTemperature;
  c.relativehumidity2M = e.relativehumidity2M;
  c.precipitation = e.precipitation;
  c.rain = e.rain;
  c.surfacePressure = e.surfacePressure;
  c.visibility = e.visibility;
  c.evapotranspiration = e.evapotranspiration;
  c.windspeed10M = e.windspeed10M;
  c.winddirection10M = e.winddirection10M;
  c.windgusts10M = e.windgusts10M;
  c.cloudcover = e.cloudcover;
  c.uvIndex = e.uvIndex;
  c.dewpoint2M = e.dewpoint2M;
  c.precipitationProbability = e.precipitationProbability;
  c.shortwaveRadiation = e.shortwaveRadiation;
  c.europeanAqi = e.europeanAqi;
  c.usAqi = e.usAqi;
  c.pm25 = e.pm25;
  c.pm10 = e.pm10;
  c.ozone = e.ozone;
  c.co = e.co;
  c.no2 = e.no2;
  c.so2 = e.so2;
  c.timeDaily = e.timeDaily;
  c.weathercodeDaily = e.weathercodeDaily;
  c.temperature2MMax = e.temperature2MMax;
  c.temperature2MMin = e.temperature2MMin;
  c.apparentTemperatureMax = e.apparentTemperatureMax;
  c.apparentTemperatureMin = e.apparentTemperatureMin;
  c.sunrise = e.sunrise;
  c.sunset = e.sunset;
  c.moonrise = e.moonrise;
  c.moonset = e.moonset;
  c.moonPhase = e.moonPhase;
  c.precipitationSum = e.precipitationSum;
  c.precipitationProbabilityMax = e.precipitationProbabilityMax;
  c.windspeed10MMax = e.windspeed10MMax;
  c.windgusts10MMax = e.windgusts10MMax;
  c.uvIndexMax = e.uvIndexMax;
  c.rainSum = e.rainSum;
  c.winddirection10MDominant = e.winddirection10MDominant;
  c.timezone = e.timezone;
  c.utcOffsetSeconds = e.utcOffsetSeconds;
  c.clockSkewSeconds = e.clockSkewSeconds;
  c.timestamp = e.timestamp;
  c.lat = e.lat;
  c.lon = e.lon;
  c.city = e.city;
  c.district = e.district;
  c.index = e.index;
  if (e.id != null) c.id = e.id!;
  return c;
}

/// Builds a [WeatherForecast] from forecast fields on a [SavedPlace].
WeatherForecast forecastFromSavedPlace(SavedPlace place) => place.toForecast();
