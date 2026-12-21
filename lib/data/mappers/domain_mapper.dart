import 'package:rain/data/mappers/forecast_mapper.dart' as forecast;
import 'package:rain/data/mappers/place_mapper.dart' as place;
import 'package:rain/data/mappers/settings_mapper.dart' as settings;
import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/entities.dart';

/// Maps between Isar persistence models and domain entities.
class DomainMapper {
  DomainMapper._();

  static AppSettings settingsToDomain(Settings s) =>
      settings.settingsToDomain(s);

  static void applySettingsToIsar(AppSettings e, Settings s) =>
      settings.applySettingsToIsar(e, s);

  static Settings settingsToIsar(AppSettings e, {Settings? existing}) =>
      settings.settingsToIsar(e, existing: existing);

  static WeatherForecast forecastToDomain(MainWeatherCache c) =>
      forecast.forecastToDomain(c);

  static MainWeatherCache forecastToIsar(
    WeatherForecast e, {
    MainWeatherCache? existing,
  }) => forecast.forecastToIsar(e, existing: existing);

  static GeoPlace placeToDomain(LocationCache c) => place.placeToDomain(c);

  static LocationCache placeToIsar(GeoPlace e, {LocationCache? existing}) =>
      place.placeToIsar(e, existing: existing);

  static void applyPlaceToIsar(GeoPlace e, LocationCache c) =>
      place.applyPlaceToIsar(e, c);

  static SavedPlace cardToDomain(WeatherCard c) => forecast.cardToDomain(c);

  static WeatherCard cardToIsar(SavedPlace e, {WeatherCard? existing}) =>
      forecast.cardToIsar(e, existing: existing);

  /// Builds a [WeatherForecast] from forecast fields on a [SavedPlace].
  static WeatherForecast forecastFromSavedPlace(SavedPlace place) =>
      forecast.forecastFromSavedPlace(place);
}
