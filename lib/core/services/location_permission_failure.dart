/// Thrown when the user denies location permission (soft or permanent).
class LocationPermissionFailure implements Exception {
  const LocationPermissionFailure({required this.deniedForever});

  /// True when permission is permanently denied and settings must be opened.
  final bool deniedForever;

  /// i18n key for snackbars / user messages.
  String get messageKey => deniedForever
      ? 'location_permission_denied_forever'
      : 'location_permission_denied';

  @override
  String toString() =>
      'LocationPermissionFailure(deniedForever: $deniedForever)';
}
