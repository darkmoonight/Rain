import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/datasources/librewxr_alerts_bbox.dart';

void main() {
  group('clampLibreWxrAlertsBbox', () {
    test('shrinks world bbox around the viewport center', () {
      final clamped = clampLibreWxrAlertsBbox(
        west: -180,
        south: -90,
        east: 180,
        north: 90,
      );

      expect(clamped.east - clamped.west, lessThanOrEqualTo(60.0001));
      expect(clamped.north - clamped.south, lessThanOrEqualTo(40.0001));
      expect(clamped.west, lessThanOrEqualTo(clamped.east));
      expect((clamped.west + clamped.east) / 2, closeTo(0, 0.01));
      expect((clamped.south + clamped.north) / 2, closeTo(0, 0.01));
    });

    test('keeps small bboxes unchanged', () {
      final clamped = clampLibreWxrAlertsBbox(
        west: -68,
        south: 17,
        east: -65,
        north: 19,
      );
      expect(clamped.west, closeTo(-68, 0.01));
      expect(clamped.south, closeTo(17, 0.01));
      expect(clamped.east, closeTo(-65, 0.01));
      expect(clamped.north, closeTo(19, 0.01));
    });

    test('clamps a wide Europe-centered view', () {
      final clamped = clampLibreWxrAlertsBbox(
        west: -20,
        south: 30,
        east: 50,
        north: 70,
      );
      expect(clamped.east - clamped.west, lessThanOrEqualTo(60.0001));
      expect(clamped.north - clamped.south, lessThanOrEqualTo(40.0001));
      expect((clamped.west + clamped.east) / 2, closeTo(15, 0.5));
    });
  });

  group('libreWxrAlertsSimplifyForBbox', () {
    test('uses large simplify for wide spans', () {
      final bbox = clampLibreWxrAlertsBbox(
        west: -180,
        south: -90,
        east: 180,
        north: 90,
      );
      expect(
        libreWxrAlertsSimplifyForBbox(bbox),
        AppConstants.libreWxrAlertsSimplifyLarge,
      );
    });

    test('uses default simplify for tight spans', () {
      const bbox = (west: -68.0, south: 17.0, east: -65.0, north: 19.0);
      expect(
        libreWxrAlertsSimplifyForBbox(bbox),
        AppConstants.libreWxrAlertsSimplify,
      );
    });
  });
}
