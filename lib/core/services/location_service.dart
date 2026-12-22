import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:rain/core/services/location_permission_failure.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/location_label.dart';

/// Callers should check [isServiceEnabled] before [getCurrentPlace] or [determinePosition].
class LocationService {
  /// Optional [geocoding] lets tests skip the real plugin, which needs a platform factory.
  LocationService({Geocoding? geocoding}) : _geocodingOrNull = geocoding;

  Geocoding? _geocodingOrNull;

  Geocoding get _geocoding => _geocodingOrNull ??= Geocoding();

  /// Throws [LocationPermissionFailure] when access is denied.
  Future<Position> determinePosition() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationPermissionFailure(deniedForever: false);
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionFailure(deniedForever: true);
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  /// Prefers platform reverse geocoding, then [resolveLabels], then a coordinate label.
  Future<({double lat, double lon, String city, String district})?>
  getCurrentPlace({
    Future<({String city, String district})?> Function(double lat, double lon)?
    resolveLabels,
  }) async {
    final position = await determinePosition();

    try {
      final placemarks = await _geocoding
          .placemarkFromCoordinates(position.latitude, position.longitude)
          .timeout(const Duration(seconds: 5));
      final place = parsePlaceFromPlacemarks(position, placemarks);
      if (place != null) return place;
    } catch (e, st) {
      debugLogError('LocationService.geocoder', e, st);
    }

    if (resolveLabels != null) {
      try {
        final labels = await resolveLabels(
          position.latitude,
          position.longitude,
        ).timeout(const Duration(seconds: 5));
        if (labels != null &&
            (hasNonEmptyLocationText(labels.city) ||
                hasNonEmptyLocationText(labels.district))) {
          return (
            lat: position.latitude,
            lon: position.longitude,
            city: labels.city,
            district: labels.district,
          );
        }
      } catch (e, st) {
        debugLogError('LocationService.reverseGeocode', e, st);
      }
    }

    final coordinateLabel =
        '${position.latitude.toStringAsFixed(3)}, '
        '${position.longitude.toStringAsFixed(3)}';
    return (
      lat: position.latitude,
      lon: position.longitude,
      city: coordinateLabel,
      district: '',
    );
  }

  /// Prefers locality over coarser placemark fields; null if city and district are empty.
  @visibleForTesting
  static ({double lat, double lon, String city, String district})?
  parsePlaceFromPlacemarks(Position position, List<Placemark> placemarks) {
    if (placemarks.isEmpty) return null;
    final place = placemarks.first;
    final city = firstNonEmptyLocationLabel([
      place.locality,
      place.subAdministrativeArea,
      place.name,
      place.subLocality,
    ]);
    final district = firstNonEmptyLocationLabel([
      place.administrativeArea,
      place.subAdministrativeArea,
    ]);
    if (city.isEmpty && district.isEmpty) return null;
    return (
      lat: position.latitude,
      lon: position.longitude,
      city: city,
      district: district,
    );
  }

  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
