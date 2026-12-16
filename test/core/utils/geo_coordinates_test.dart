import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/utils/geo_coordinates.dart';

void main() {
  group('GeoCoordinates.same', () {
    test('matches coordinates equal at 4 decimal places', () {
      expect(
        GeoCoordinates.same(55.75001, 37.62001, 55.75002, 37.62002),
        isTrue,
      );
    });

    test('rejects coordinates that differ beyond 4 decimal places', () {
      expect(GeoCoordinates.same(55.7500, 37.6200, 55.7510, 37.6200), isFalse);
    });

    test('rejects null coordinates', () {
      expect(GeoCoordinates.same(null, 1, 1, 1), isFalse);
      expect(GeoCoordinates.same(1, null, 1, 1), isFalse);
    });
  });
}
