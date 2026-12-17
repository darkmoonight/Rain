import '../../helpers/fake_geolocator.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/utils/location_label.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:rain/core/services/location_permission_failure.dart';
import 'package:rain/core/services/location_service.dart';

Position _testPosition({double lat = 55.75, double lon = 37.62}) {
  return Position(
    latitude: lat,
    longitude: lon,
    timestamp: DateTime.utc(2026, 6, 5, 12),
    accuracy: 0,
    altitude: 0,
    heading: 0,
    speed: 0,
    speedAccuracy: 0,
    altitudeAccuracy: 0,
    headingAccuracy: 0,
  );
}

void main() {
  group('firstNonEmptyLocationLabel', () {
    test('returns first trimmed non-empty value', () {
      expect(
        firstNonEmptyLocationLabel([null, '  ', 'Berlin', 'Moscow']),
        'Berlin',
      );
    });

    test('returns empty string when all values are blank', () {
      expect(firstNonEmptyLocationLabel([null, '', '   ']), '');
    });
  });

  group('LocationService.parsePlaceFromPlacemarks', () {
    test('builds city and district from placemark fields', () {
      final place = LocationService.parsePlaceFromPlacemarks(_testPosition(), [
        const Placemark(
          locality: 'Moscow',
          administrativeArea: 'Moscow Oblast',
        ),
      ]);

      expect(place, isNotNull);
      expect(place!.city, 'Moscow');
      expect(place.district, 'Moscow Oblast');
      expect(place.lat, 55.75);
      expect(place.lon, 37.62);
    });

    test('returns null when placemarks are empty', () {
      expect(
        LocationService.parsePlaceFromPlacemarks(_testPosition(), []),
        isNull,
      );
    });

    test('returns null when city and district cannot be resolved', () {
      expect(
        LocationService.parsePlaceFromPlacemarks(_testPosition(), [
          const Placemark(),
        ]),
        isNull,
      );
    });
  });

  group('LocationPermissionFailure', () {
    test('maps denied to location_permission_denied', () {
      expect(
        const LocationPermissionFailure(deniedForever: false).messageKey,
        'location_permission_denied',
      );
    });

    test('maps deniedForever to location_permission_denied_forever', () {
      expect(
        const LocationPermissionFailure(deniedForever: true).messageKey,
        'location_permission_denied_forever',
      );
    });
  });

  group('LocationService.determinePosition', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    test('throws LocationPermissionFailure when permission denied', () async {
      installFakeGeolocator(
        FakeGeolocatorConfig(permission: LocationPermission.denied.index),
      );

      await expectLater(
        LocationService().determinePosition(),
        throwsA(
          isA<LocationPermissionFailure>().having(
            (e) => e.deniedForever,
            'deniedForever',
            isFalse,
          ),
        ),
      );
    });

    test(
      'throws LocationPermissionFailure when permission denied forever',
      () async {
        installFakeGeolocator(
          FakeGeolocatorConfig(
            permission: LocationPermission.deniedForever.index,
          ),
        );

        await expectLater(
          LocationService().determinePosition(),
          throwsA(
            isA<LocationPermissionFailure>().having(
              (e) => e.deniedForever,
              'deniedForever',
              isTrue,
            ),
          ),
        );
      },
    );
  });
}
