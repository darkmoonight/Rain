/// Device capabilities captured at startup.
class DeviceFeatureInfo {
  const DeviceFeatureInfo({this.edgeToEdgeAvailable = false});

  /// Whether transparent navigation bars are supported.
  final bool edgeToEdgeAvailable;
}
