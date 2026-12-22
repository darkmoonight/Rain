import 'package:isar_community/isar.dart';
import 'package:rain/domain/entities/app_settings.dart';
import 'package:rain/domain/entities/device_feature_info.dart';
import 'package:rain/domain/entities/geo_place.dart';

class AppBootstrap {
  const AppBootstrap({
    required this.isar,
    required this.settings,
    required this.locationCache,
    this.device = const DeviceFeatureInfo(),
    this.rescheduleForecastNotifications = false,
  });

  final Isar isar;

  final AppSettings settings;

  final GeoPlace locationCache;

  final DeviceFeatureInfo device;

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
