import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/test_helpers.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/unit_format.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_metric.dart';
import 'package:rain/features/weather/presentation/widgets/charts/hourly_chart_series.dart';

void main() {
  setUpAll(() async => initTestEnvironment());

  group('HourlyChartSeries', () {
    late SavedPlace card;

    setUp(() {
      card = SavedPlace.fromForecastAndPlace(
        sampleWeatherForecast(),
        sampleGeoPlace(),
      );
    });

    test(
      'dayHourIndices returns 24 slots for day 0 when enough hours exist',
      () {
        final extended = dailyDetailSavedPlace();
        final indices = HourlyChartSeries.dayHourIndices(extended, 0);
        expect(indices.length, 24);
        expect(indices.first, 0);
        expect(indices.last, 23);
      },
    );

    test('slice extracts temperature for the selected day', () {
      final points = HourlyChartSeries.slice(
        card,
        0,
        HourlyChartMetric.temperature,
      );
      expect(points, isNotEmpty);
      expect(points.first.value, isNotNull);
      expect(points.every((p) => p.timeIso.isNotEmpty), isTrue);
    });

    test('slice is null-safe when a series is missing', () {
      final empty = card.copyWith(precipitation: null);
      final points = HourlyChartSeries.slice(
        empty,
        0,
        HourlyChartMetric.precipitation,
      );
      expect(points.every((p) => p.value == null), isTrue);
    });

    test('highlightIndexInDay finds the hour within the day slice', () {
      final extended = dailyDetailSavedPlace();
      expect(HourlyChartSeries.highlightIndexInDay(extended, 1, 30), 6);
      expect(HourlyChartSeries.highlightIndexInDay(extended, 0, 30), -1);
    });

    test('formatRawValue uses StatusData units', () {
      final settings = DomainMapper.settingsToDomain(Settings());
      final statusData = StatusData(
        settings: settings,
        locale: const Locale('en'),
        units: UnitFormat.fromSettings(settings),
      );
      final text = HourlyChartSeries.formatRawValue(
        12.5,
        HourlyChartMetric.temperature,
        statusData,
      );
      expect(text, contains('°'));
    });

    test('fromDescLabelKey maps chartable labels and skips direction', () {
      expect(
        HourlyChartMetric.fromDescLabelKey('precipitation'),
        HourlyChartMetric.precipitation,
      );
      expect(HourlyChartMetric.fromDescLabelKey('direction'), isNull);
      expect(
        HourlyChartMetric.fromDescLabelKey('temperature'),
        HourlyChartMetric.temperature,
      );
      expect(
        HourlyChartMetric.fromDescLabelKey('airQuality'),
        HourlyChartMetric.airQuality,
      );
    });

    test('airQuality slice uses european or us series by aqiStandard', () {
      final withAqi = SavedPlace.fromForecastAndPlace(
        sampleWeatherForecast().copyWith(
          europeanAqi: [12.0, 18.0],
          usAqi: [40.0, 55.0],
        ),
        sampleGeoPlace(),
      );
      final eu = DomainMapper.settingsToDomain(
        Settings()..aqiStandard = 'european',
      );
      final us = DomainMapper.settingsToDomain(
        Settings()..aqiStandard = 'american',
      );

      final euPoints = HourlyChartSeries.slice(
        withAqi,
        0,
        HourlyChartMetric.airQuality,
        settings: eu,
      );
      final usPoints = HourlyChartSeries.slice(
        withAqi,
        0,
        HourlyChartMetric.airQuality,
        settings: us,
      );

      expect(euPoints.first.value, 12.0);
      expect(usPoints.first.value, 40.0);
    });

    test('highlight stays -1 when hour is outside selected chart day', () {
      final extended = dailyDetailSavedPlace();
      expect(HourlyChartSeries.highlightIndexInDay(extended, 2, 10), -1);
      expect(HourlyChartSeries.highlightIndexInDay(extended, 0, 10), 10);
    });
  });
}
