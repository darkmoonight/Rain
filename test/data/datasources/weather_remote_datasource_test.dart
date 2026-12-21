import 'dart:async';

import '../../helpers/fixtures.dart';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/data/datasources/air_quality_remote_datasource.dart';
import 'package:rain/data/datasources/weather_remote_datasource.dart';

void main() {
  group('WeatherRemoteDatasource', () {
    late WeatherRemoteDatasource datasource;

    setUp(() {
      datasource = createFakeWeatherRemoteDatasource();
    });

    test('fetchWeather maps API response to WeatherForecast', () async {
      final cache = await datasource.fetchWeather(55.75, 37.62);
      expect(cache.timezone, 'Europe/Moscow');
      expect(cache.temperature2M, [20.0, 21.0]);
      expect(cache.europeanAqi, [28.0, 32.0]);
      expect(cache.pm25, [8.4, 9.1]);
    });

    test('fetchWeather succeeds when air quality API fails', () async {
      var aqCalls = 0;
      final dio = createFakeWeatherDio();
      final failingAq = AirQualityRemoteDatasource(
        dio: Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                aqCalls++;
                handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.connectionError,
                  ),
                );
              },
            ),
          ),
      );
      final resilientDatasource = WeatherRemoteDatasource(
        dio: dio,
        dioLocation: dio,
        airQuality: failingAq,
      );

      final cache = await resilientDatasource.fetchWeather(55.75, 37.62);

      expect(cache.temperature2M, [20.0, 21.0]);
      expect(cache.europeanAqi, isNull);
      expect(aqCalls, 1);
    });

    test('fetchWeather returns before hanging air quality completes', () async {
      var aqCalls = 0;
      final aqRelease = Completer<void>();
      addTearDown(() {
        if (!aqRelease.isCompleted) aqRelease.complete();
      });
      final weatherDio = createFakeWeatherDio();
      final hangingAq = AirQualityRemoteDatasource(
        dio: Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) async {
                aqCalls++;
                await aqRelease.future;
                handler.resolve(
                  Response(
                    requestOptions: options,
                    data: sampleAirQualityJson(),
                    statusCode: 200,
                  ),
                );
              },
            ),
          ),
      );
      final datasource = WeatherRemoteDatasource(
        dio: weatherDio,
        dioLocation: weatherDio,
        airQuality: hangingAq,
      );

      final cache = await datasource.fetchWeather(55.75, 37.62);

      expect(cache.temperature2M, [20.0, 21.0]);
      expect(cache.europeanAqi, isNull);
      expect(aqCalls, 1);
    });

    test('concurrent fetchWeather calls share one in-flight request', () async {
      var weatherCalls = 0;
      var aqCalls = 0;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              if (options.uri.host.contains('air-quality')) {
                aqCalls++;
                handler.resolve(
                  Response(
                    requestOptions: options,
                    data: sampleAirQualityJson(),
                    statusCode: 200,
                  ),
                );
                return;
              }
              weatherCalls++;
              handler.resolve(
                Response(
                  requestOptions: options,
                  data: sampleWeatherJson(),
                  statusCode: 200,
                ),
              );
            },
          ),
        );
      final datasource = WeatherRemoteDatasource(
        dio: dio,
        dioLocation: dio,
        airQuality: AirQualityRemoteDatasource(dio: dio),
      );

      final results = await Future.wait([
        datasource.fetchWeather(55.75, 37.62),
        datasource.fetchWeather(55.75, 37.62),
      ]);

      expect(results, hasLength(2));
      expect(results.first.temperature2M, [20.0, 21.0]);
      expect(weatherCalls, 1);
      expect(aqCalls, 1);
    });

    test('fetchWeatherCard includes location metadata', () async {
      final card = await datasource.fetchWeatherCard(
        55.75,
        37.62,
        'Moscow',
        'Moscow Oblast',
      );

      expect(card.city, 'Moscow');
      expect(card.district, 'Moscow Oblast');
      expect(card.lat, 55.75);
      expect(card.timezone, 'Europe/Moscow');
    });

    test('searchCities returns normalized results', () async {
      final results = await datasource.searchCities('Moscow', 'en');
      expect(results, hasLength(1));
      expect(results.first.name, 'Moscow');
    });

    test('searchCities returns empty when API has no matches', () async {
      final emptyDio = createFakeWeatherDio(cityJson: {'results': []});
      final emptyDatasource = WeatherRemoteDatasource(
        dio: emptyDio,
        dioLocation: emptyDio,
      );

      final results = await emptyDatasource.searchCities('Nowhere', 'en');

      expect(results, isEmpty);
    });

    test('reverseGeocode maps Nominatim address fields', () async {
      final results = await datasource.reverseGeocode(
        55.75,
        37.62,
        languageCode: 'en',
      );

      expect(results, isNotNull);
      expect(results!.city, 'Moscow');
      expect(results.district, 'Central Federal District');
    });

    test('parseNominatimLabels returns null for empty address', () {
      expect(
        WeatherRemoteDatasource.parseNominatimLabels({'address': {}}),
        isNull,
      );
    });
  });
}
