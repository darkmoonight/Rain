import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/network/rain_dio.dart';
import 'package:rain/data/datasources/air_quality_remote_datasource.dart';

void main() {
  group('AirQualityRemoteDatasource', () {
    test('fetchAirQuality parses hourly AQI response', () async {
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) => handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'hourly': {
                    'time': ['2026-06-05T00:00', '2026-06-05T01:00'],
                    'european_aqi': [28, 32],
                    'us_aqi': [45, 50],
                    'pm2_5': [8.4, 9.1],
                    'pm10': [12.0, 13.0],
                    'ozone': [60.0, 61.0],
                    'carbon_monoxide': [200.0, 201.0],
                    'nitrogen_dioxide': [10.0, 11.0],
                    'sulphur_dioxide': [2.0, 2.1],
                  },
                },
              ),
            ),
          ),
        );

      final datasource = AirQualityRemoteDatasource(dio: dio);
      final result = await datasource.fetchAirQuality(55.75, 37.62);

      expect(result, isNotNull);
      expect(result!.hourly.europeanAqi, [28, 32]);
      expect(result.hourly.pm25, [8.4, 9.1]);
    });

    test('fetchAirQuality returns null on network failure', () async {
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) => handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
            ),
          ),
        );

      final datasource = AirQualityRemoteDatasource(dio: dio);
      final result = await datasource.fetchAirQuality(55.75, 37.62);

      expect(result, isNull);
    });

    test('fetchAirQuality defaults to the shared 15s HTTP timeout', () {
      final datasource = AirQualityRemoteDatasource(dio: Dio());
      expect(datasource.timeout, rainHttpTimeout);
    });

    test(
      'fetchAirQuality succeeds when the response arrives within the timeout',
      () async {
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) async {
                await Future<void>.delayed(const Duration(milliseconds: 50));
                handler.resolve(
                  Response(
                    requestOptions: options,
                    data: {
                      'hourly': {
                        'time': ['2026-06-05T00:00'],
                        'european_aqi': [28],
                        'us_aqi': [45],
                        'pm2_5': [8.4],
                        'pm10': [12.0],
                        'ozone': [60.0],
                        'carbon_monoxide': [200.0],
                        'nitrogen_dioxide': [10.0],
                        'sulphur_dioxide': [2.0],
                      },
                    },
                    statusCode: 200,
                  ),
                );
              },
            ),
          );

        final datasource = AirQualityRemoteDatasource(
          dio: dio,
          timeout: rainHttpTimeout,
        );
        final result = await datasource.fetchAirQuality(55.75, 37.62);

        expect(result, isNotNull);
        expect(result!.hourly.europeanAqi, [28]);
      },
    );

    test('fetchAirQuality returns null when the deadline expires', () async {
      final hang = Completer<void>();
      addTearDown(() {
        if (!hang.isCompleted) hang.complete();
      });
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              await hang.future;
              handler.resolve(
                Response(
                  requestOptions: options,
                  data: {'hourly': <String, dynamic>{}},
                  statusCode: 200,
                ),
              );
            },
          ),
        );

      final datasource = AirQualityRemoteDatasource(
        dio: dio,
        timeout: const Duration(milliseconds: 50),
      );
      final result = await datasource.fetchAirQuality(55.75, 37.62);

      expect(result, isNull);
    });

    test(
      'concurrent fetchAirQuality calls share one in-flight request',
      () async {
        var calls = 0;
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                calls++;
                handler.resolve(
                  Response(
                    requestOptions: options,
                    data: {
                      'hourly': {
                        'time': ['2026-06-05T00:00'],
                        'european_aqi': [28],
                        'us_aqi': [45],
                        'pm2_5': [8.4],
                        'pm10': [12.0],
                        'ozone': [60.0],
                        'carbon_monoxide': [200.0],
                        'nitrogen_dioxide': [10.0],
                        'sulphur_dioxide': [2.0],
                      },
                    },
                    statusCode: 200,
                  ),
                );
              },
            ),
          );

        final datasource = AirQualityRemoteDatasource(dio: dio);
        final results = await Future.wait([
          datasource.fetchAirQuality(55.75, 37.62),
          datasource.fetchAirQuality(55.75, 37.62),
        ]);

        expect(results, hasLength(2));
        expect(results.first, isNotNull);
        expect(calls, 1);
      },
    );

    test('shares one request for coordinates that round together', () async {
      var calls = 0;
      final latitudes = <String>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              calls++;
              latitudes.add(options.uri.queryParameters['latitude']!);
              handler.resolve(
                Response(
                  requestOptions: options,
                  data: {
                    'hourly': {
                      'time': ['2026-06-05T00:00'],
                      'european_aqi': [28],
                      'us_aqi': [45],
                      'pm2_5': [8.4],
                      'pm10': [12.0],
                      'ozone': [60.0],
                      'carbon_monoxide': [200.0],
                      'nitrogen_dioxide': [10.0],
                      'sulphur_dioxide': [2.0],
                    },
                  },
                  statusCode: 200,
                ),
              );
            },
          ),
        );

      final datasource = AirQualityRemoteDatasource(dio: dio);
      final results = await Future.wait([
        datasource.fetchAirQuality(55.751, 37.621),
        datasource.fetchAirQuality(55.754, 37.624),
      ]);

      expect(results, hasLength(2));
      expect(results.first, isNotNull);
      expect(calls, 1);
      expect(latitudes, ['55.75']);
    });

    test('fetchAirQuality returns null on malformed payload', () async {
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) => handler.resolve(
              Response(requestOptions: options, data: 'not-a-map'),
            ),
          ),
        );

      final datasource = AirQualityRemoteDatasource(dio: dio);
      final result = await datasource.fetchAirQuality(55.75, 37.62);

      expect(result, isNull);
    });
  });
}
