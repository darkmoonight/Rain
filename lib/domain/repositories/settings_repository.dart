import 'package:rain/domain/entities/app_settings.dart';
import 'package:rain/domain/entities/geo_place.dart';

abstract class SettingsRepository {
  /// Defaults when no settings row exists.
  Future<AppSettings> getSettings();

  Future<void> save(AppSettings settings);

  Future<void> persistClockSkew(int clockSkewSeconds);

  /// Empty place when no location is stored.
  Future<GeoPlace> getLocationCache();
}
