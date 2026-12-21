import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/unit_format.dart';
import 'package:rain/domain/entities/entities.dart';

import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() async => initTestEnvironment());

  group('StatusData formatting', () {
    test('formats temperature with unit suffix', () {
      const settings = AppSettings(degrees: 'celsius');
      final status = StatusData(
        settings: settings,
        locale: const Locale('en'),
        units: UnitFormat.fromSettings(settings),
      );
      expect(status.getDegree(20), '20.0°C');
    });

    test('formats wind speed with localized unit', () {
      const settings = AppSettings(wind: 'kph');
      final status = StatusData(
        settings: settings,
        locale: const Locale('en'),
        units: UnitFormat.fromSettings(settings),
      );
      expect(status.getSpeed(10), contains('10'));
    });

    test('returns empty strings for null values', () {
      const settings = AppSettings();
      final status = StatusData(
        settings: settings,
        locale: const Locale('en'),
        units: UnitFormat.fromSettings(settings),
      );
      expect(status.getDegree(null), '');
      expect(status.getSpeed(null), '');
    });

    test('ignores settings that do not change formatted output', () {
      const base = AppSettings(
        clockSkewSeconds: 0,
        widgetBackgroundOpacity: 40,
      );
      const skewed = AppSettings(
        clockSkewSeconds: 12,
        widgetBackgroundOpacity: 80,
      );
      final left = StatusData(
        settings: base,
        locale: const Locale('en'),
        units: UnitFormat.fromSettings(base),
      );
      final right = StatusData(
        settings: skewed,
        locale: const Locale('en'),
        units: UnitFormat.fromSettings(skewed),
      );
      expect(left, right);

      const wind = AppSettings(wind: 'mph');
      final changed = StatusData(
        settings: wind,
        locale: const Locale('en'),
        units: UnitFormat.fromSettings(wind),
      );
      expect(left, isNot(changed));
    });
  });
}
