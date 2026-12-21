import 'package:isar_community/isar.dart';
import 'package:rain/domain/entities/app_settings.dart';
import 'package:rain/domain/entities/device_feature_info.dart';
import 'package:rain/domain/entities/geo_place.dart';

/// Immutable startup context created during app initialization.
class AppBootstrap {
  const AppBootstrap({
    required this.isar,
    required this.settings,
    required this.locationCache,
    this.device = const DeviceFeatureInfo(),
    this.rescheduleForecastNotifications = false,
  });

  /// Local database opened before the first frame.
  final Isar isar;

  /// Persisted user settings loaded at startup.
  final AppSettings settings;

  /// Last known location used for the initial weather request.
  final GeoPlace locationCache;

  /// Device capabilities captured at startup.
  final DeviceFeatureInfo device;

  /// Whether forecast notifications should be rescheduled on this launch.
  final bool rescheduleForecastNotifications;

  AppBootstrap copyWith({
    AppSettings? settings,
    GeoPlace? locationCache,
    DeviceFeatureInfo? device,
    bool? rescheduleForecastNotifications,
  }) => AppBootstrap(
    isar: isar,
    settings: settings ?? this.settings,
    locationCache: locationCache ?? this.locationCache,
    device: device ?? this.device,
    rescheduleForecastNotifications:
        rescheduleForecastNotifications ?? this.rescheduleForecastNotifications,
  );
}
