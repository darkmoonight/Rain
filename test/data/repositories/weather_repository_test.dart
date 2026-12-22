import '../../helpers/fixtures.dart';

import '../../helpers/isar_test_helper.dart';

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/weather/aqi_series.dart';
import 'package:rain/data/datasources/air_quality_remote_datasource.dart';
import 'package:rain/data/datasources/weather_local_datasource.dart';
import 'package:rain/data/datasources/weather_remote_datasource.dart';
import 'package:rain/data/models/air_quality_api.dart';
import 'package:rain/data/repositories/weather_repository.dart';
import 'package:rain/domain/entities/geo_place.dart';
import 'package:rain/domain/repositories/weather_repository.dart';

void main() {
  late TestIsarContext ctx;
  late WeatherRepository repository;

  setUp(() async {
    ctx = await openTestIsar();
    final remote = createFakeWeatherRemoteDatasource();
    final local = WeatherLocalDatasource(ctx.isar);
    repository = IsarWeatherRepository(remote, local);
  });

  tearDown(() async {});

  group('WeatherRepository', () {
    test('fetchWeather returns mapped cache from remote', () async {
      final weather = await repository.fetchWeather(55.75, 37.62);
      expect(weather.timezone, 'Europe/Moscow');
      expect(weather.temperature2M, isNotEmpty);
      expect(weather.europeanAqi, isNotEmpty);
    });

    test('writeCache and readCache round-trip', () async {
      final weather = sampleWeatherForecast();
      final location = sampleGeoPlace();

      await repository.writeCache(weather, location);
      final cached = await repository.readCache();

      expect(cached.weather, isNotNull);
      expect(cached.location?.city, 'Moscow');
    });

    test('isCacheExpired reflects local datasource state', () async {
      await repository.writeCache(
        sampleWeatherForecast().copyWith(timestamp: DateTime(2026, 6, 4)),
        sampleGeoPlace(),
      );

      expect(await repository.isCacheExpired(DateTime(2026, 6, 5)), isTrue);
    });

    test('clearMainAndLocation removes both caches', () async {
      await repository.writeCache(sampleWeatherForecast(), sampleGeoPlace());

      await repository.clearMainAndLocation();
      final cached = await repository.readCache();

      expect(cached.weather, isNull);
      expect(cached.location, isNull);
    });

    test('clearMainOnly keeps location', () async {
      await repository.writeCache(sampleWeatherForecast(), sampleGeoPlace());

      await repository.clearMainOnly();
      final cached = await repository.readCache();

      expect(cached.weather, isNull);
      expect(cached.location, isNotNull);
    });

    test(
      'soft-fail refresh preserves previous AQI before writeCache',
      () async {
        final previous = sampleWeatherForecast().copyWith(
          europeanAqi: [28.0, 32.0],
          usAqi: [45.0, 55.0],
        );
        await repository.writeCache(previous, sampleGeoPlace());

        final failingAq = AirQualityRemoteDatasource(
          dio: Dio()
            ..interceptors.add(
              InterceptorsWrapper(
                onRequest: (options, handler) => handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.connectionError,
                  ),
                ),
              ),
            ),
        );
        final dio = createFakeWeatherDio();
        final resilient = IsarWeatherRepository(
          WeatherRemoteDatasource(
            dio: dio,
            dioLocation: dio,
            airQuality: failingAq,
          ),
          WeatherLocalDatasource(ctx.isar),
        );

        final fetched = await resilient.fetchWeather(55.75, 37.62);
        expect(AqiSeries.hasForecastSeries(fetched), isFalse);

        final cached = await resilient.readCache();
        final preserved = AqiSeries.preserveForecast(fetched, cached.weather);
        await resilient.writeCache(preserved, sampleGeoPlace());

        final after = await resilient.readCache();
        expect(after.weather?.europeanAqi, [28.0, 32.0]);
        expect(after.weather?.usAqi, [45.0, 55.0]);
      },
    );

    test(
      'backfillMainAirQuality merges AQ into cache without series',
      () async {
        await repository.writeCache(
          sampleWeatherForecast().copyWith(
            europeanAqi: null,
            usAqi: null,
            pm25: null,
            pm10: null,
            ozone: null,
            co: null,
            no2: null,
            so2: null,
          ),
          sampleGeoPlace(),
        );
        expect(
          AqiSeries.hasForecastSeries((await repository.readCache()).weather!),
          isFalse,
        );

        final updated = await repository.backfillMainAirQuality(55.75, 37.62);

        expect(updated, isNotNull);
        expect(AqiSeries.hasForecastSeries(updated!), isTrue);
        expect(updated.europeanAqi, isNotEmpty);

        final cached = await repository.readCache();
        expect(AqiSeries.hasForecastSeries(cached.weather!), isTrue);
      },
    );

    test(
      'backfillMainAirQuality is a no-op when AQI already present',
      () async {
        await repository.writeCache(
          sampleWeatherForecast().copyWith(europeanAqi: [28.0, 32.0]),
          sampleGeoPlace(),
        );

        final updated = await repository.backfillMainAirQuality(55.75, 37.62);
        expect(updated, isNull);
      },
    );

    test('backfillMainAirQuality does not restore a city replaced during the fetch', () async {
      final started = Completer<void>();
      final release = Completer<void>();
      final dio = createFakeWeatherDio();
      final remote = _GatedAirQualityRemote(
        dio: dio,
        started: started,
        release: release.future,
      );
      final gated = IsarWeatherRepository(
        remote,
        WeatherLocalDatasource(ctx.isar),
      );
      final withoutAqi = sampleWeatherForecast().copyWith(
        europeanAqi: null,
        usAqi: null,
        pm25: null,
        pm10: null,
        ozone: null,
        co: null,
        no2: null,
        so2: null,
      );
      await gated.writeCache(withoutAqi, sampleGeoPlace());

      final pending = gated.backfillMainAirQuality(55.75, 37.62);
      await started.future;
      await gated.writeCache(
        withoutAqi,
        const GeoPlace(
          lat: 52.52,
          lon: 13.41,
          city: 'Berlin',
          district: 'Berlin',
        ),
      );
      release.complete();

      expect(await pending, isNull);
      final cached = await gated.readCache();
      expect(cached.location?.city, 'Berlin');
      expect(AqiSeries.hasForecastSeries(cached.weather!), isFalse);
    });
  });
}

class _GatedAirQualityRemote extends WeatherRemoteDatasource {
  _GatedAirQualityRemote({
    required super.dio,
    required this.started,
    required this.release,
  }) : super(
         dioLocation: dio,
         airQuality: AirQualityRemoteDatasource(dio: dio),
       );

  final Completer<void> started;
  final Future<void> release;

  @override
  Future<AirQualityDataApi?> fetchAirQuality(double lat, double lon) async {
    if (!started.isCompleted) started.complete();
    await release;
    return super.fetchAirQuality(lat, lon);
  }
}
