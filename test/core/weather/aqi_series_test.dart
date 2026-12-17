import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/weather/aqi_series.dart';
import 'package:rain/data/mappers/domain_mapper.dart';

import '../../helpers/fixtures.dart';

void main() {
  group('AqiSeries', () {
    test('hasForecastSeries is true when europeanAqi has values', () {
      final forecast = sampleWeatherForecast().copyWith(
        europeanAqi: [28.0, null],
      );
      expect(AqiSeries.hasForecastSeries(forecast), isTrue);
    });

    test('hasForecastSeries is false when series are null or all null', () {
      expect(
        AqiSeries.hasForecastSeries(
          sampleWeatherForecast().copyWith(
            europeanAqi: null,
            usAqi: null,
          ),
        ),
        isFalse,
      );
      expect(
        AqiSeries.hasForecastSeries(
          sampleWeatherForecast().copyWith(
            europeanAqi: [null, null],
            usAqi: [null, null],
          ),
        ),
        isFalse,
      );
    });

    test('preserveForecast keeps previous AQI when incoming has none', () {
      final previous = sampleWeatherForecast().copyWith(
        europeanAqi: [28.0, 32.0],
        usAqi: [45.0, 55.0],
        pm25: [8.0, 9.0],
      );
      final incoming = sampleWeatherForecast().copyWith(
        temperature2M: [1.0, 2.0],
        europeanAqi: null,
        usAqi: null,
        pm25: null,
        pm10: null,
        ozone: null,
        co: null,
        no2: null,
        so2: null,
      );

      final preserved = AqiSeries.preserveForecast(incoming, previous);

      expect(preserved.temperature2M, [1.0, 2.0]);
      expect(preserved.europeanAqi, [28.0, 32.0]);
      expect(preserved.usAqi, [45.0, 55.0]);
      expect(preserved.pm25, [8.0, 9.0]);
    });

    test('preserveForecast does not override incoming AQI', () {
      final previous = sampleWeatherForecast().copyWith(
        europeanAqi: [10.0, 11.0],
      );
      final incoming = sampleWeatherForecast().copyWith(
        europeanAqi: [50.0, 60.0],
      );

      final preserved = AqiSeries.preserveForecast(incoming, previous);

      expect(preserved.europeanAqi, [50.0, 60.0]);
    });

    test('preservePlace keeps previous AQI for city soft-fail merges', () {
      final previous = completeSavedPlace().copyWith(
        europeanAqi: [28.0, 32.0],
        pm25: [8.0, 9.0],
      );
      final incoming = completeSavedPlace().copyWith(
        europeanAqi: null,
        usAqi: null,
        pm25: null,
        temperature2M: [1.0, 2.0],
      );

      final preserved = AqiSeries.preservePlace(incoming, previous);

      expect(preserved.temperature2M, [1.0, 2.0]);
      expect(preserved.europeanAqi, [28.0, 32.0]);
      expect(preserved.pm25, [8.0, 9.0]);
    });
  });

  group('DomainMapper.mergeSavedPlaceForecast AQI', () {
    test('keeps target AQI when source soft-failed', () {
      final target = completeSavedPlace().copyWith(
        id: 3,
        europeanAqi: [28.0, 32.0],
        usAqi: [45.0, 55.0],
      );
      final source = completeSavedPlace().copyWith(
        europeanAqi: null,
        usAqi: null,
        pm25: null,
        temperature2M: [0.5, 1.5],
      );

      final merged = DomainMapper.mergeSavedPlaceForecast(target, source);

      expect(merged.id, 3);
      expect(merged.temperature2M, [0.5, 1.5]);
      expect(merged.europeanAqi, [28.0, 32.0]);
      expect(merged.usAqi, [45.0, 55.0]);
    });
  });
}
