import 'package:flutter_test/flutter_test.dart';
import 'package:rain/data/mappers/air_quality_mapper.dart';
import 'package:rain/data/models/air_quality_api.dart';
import 'package:rain/data/models/db.dart';

import '../../helpers/fixtures.dart';

void main() {
  group('AirQualityMapper', () {
    test('mergeIntoMainWeatherCache aligns by time', () {
      final cache = MainWeatherCache(
        time: ['2026-06-05T12:00', '2026-06-05T13:00', '2026-06-05T14:00'],
      );
      final data = AirQualityDataApi.fromJson(sampleAirQualityJson());

      AirQualityMapper.merge(cache, data);

      expect(cache.europeanAqi, [28.0, 32.0, null]);
      expect(cache.pm25, [8.4, 9.1, null]);
      expect(cache.usAqi, [45.0, 55.0, null]);
      expect(cache.co, [420.0, 510.0, null]);
      expect(cache.no2, [18.0, 22.0, null]);
      expect(cache.so2, [5.0, 6.5, null]);
    });

    test('mergeIntoWeatherCard aligns by time', () {
      final card = WeatherCard(time: ['2026-06-05T12:00', '2026-06-05T13:00']);
      final data = AirQualityDataApi.fromJson(sampleAirQualityJson());

      AirQualityMapper.merge(card, data);

      expect(card.ozone, [45.0, 48.0]);
      expect(card.europeanAqi, [28.0, 32.0]);
      expect(card.co, [420.0, 510.0]);
      expect(card.no2, [18.0, 22.0]);
      expect(card.so2, [5.0, 6.5]);
    });

    test('merge matches when AQ times include seconds', () {
      final cache = MainWeatherCache(
        time: ['2026-06-05T12:00', '2026-06-05T13:00'],
      );
      final data = AirQualityDataApi.fromJson({
        'hourly': {
          'time': ['2026-06-05T12:00:00', '2026-06-05T13:00:00'],
          'european_aqi': [28.0, 32.0],
          'us_aqi': [45.0, 55.0],
          'pm2_5': [8.4, 9.1],
          'pm10': [12.0, 13.5],
          'ozone': [45.0, 48.0],
          'carbon_monoxide': [420.0, 510.0],
          'nitrogen_dioxide': [18.0, 22.0],
          'sulphur_dioxide': [5.0, 6.5],
        },
      });

      AirQualityMapper.merge(cache, data);

      expect(cache.europeanAqi, [28.0, 32.0]);
      expect(cache.pm25, [8.4, 9.1]);
    });

    test('merge falls back to index zip when timestamps diverge', () {
      final cache = MainWeatherCache(
        time: ['2026-06-05T12:00', '2026-06-05T13:00', '2026-06-05T14:00'],
      );
      final data = AirQualityDataApi.fromJson({
        'hourly': {
          // Completely different labels → string align misses; index zip used.
          'time': ['aq-0', 'aq-1'],
          'european_aqi': [11.0, 22.0],
          'us_aqi': [30.0, 40.0],
          'pm2_5': [1.0, 2.0],
          'pm10': [3.0, 4.0],
          'ozone': [5.0, 6.0],
          'carbon_monoxide': [7.0, 8.0],
          'nitrogen_dioxide': [9.0, 10.0],
          'sulphur_dioxide': [0.5, 0.6],
        },
      });

      AirQualityMapper.merge(cache, data);

      expect(cache.europeanAqi, [11.0, 22.0, null]);
      expect(cache.usAqi, [30.0, 40.0, null]);
      expect(cache.pm25, [1.0, 2.0, null]);
    });
  });
}
