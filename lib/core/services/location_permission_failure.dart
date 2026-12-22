class LocationPermissionFailure implements Exception {
  const LocationPermissionFailure({required this.deniedForever});

  /// When true, callers must open system settings rather than re-prompt.
  final bool deniedForever;

  String get messageKey => deniedForever
      ? 'location_permission_denied_forever'
      : 'location_permission_denied';

  @override
  String toString() =>
      'LocationPermissionFailure(deniedForever: $deniedForever)';
}
