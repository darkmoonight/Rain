import 'package:material_ui/material_ui.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/core/weather/unit_converter.dart';
import 'package:rain/core/weather/unit_format.dart';
import 'package:rain/domain/entities/app_settings.dart';

/// Formats cached weather values for display using [AppSettings] and locale.
class StatusData {
  StatusData({
    required this.settings,
    required this.locale,
    required this.units,
  });

  final AppSettings settings;
  final Locale locale;
  final UnitFormat units;

  AppSettings get _unitSettings => settings.copyWith(
    degrees: units.degrees,
    roundDegree: units.roundDegree,
    timeformat: units.timeformat,
    largeElement: units.largeElement,
  );

  /// Looks up a dynamic i18n string by key.
  String _t(String key) => trDynamic(key);

  /// Returns temperature with unit suffix for display.
  String getDegree(dynamic degree) => _formatDegree(degree);

  /// Returns wind speed with localized unit for display.
  String getSpeed(int? speed) => _formatSpeed(speed);

  /// Returns pressure with localized unit for display.
  String getPressure(int? pressure) => _formatPressure(pressure);

  /// Returns visibility distance with localized unit for display.
  String getVisibility(double? length) => _formatVisibility(length);

  /// Returns precipitation amount with localized unit for display.
  String getPrecipitation(double? precipitation) =>
      _formatPrecipitation(precipitation);

  /// Formats an ISO time string using the user's clock preference.
  String getTimeFormat(String time) => _formatTime(time);

  /// Forecast slot label for notifications (date + time when not today).
  String formatForecastSlotLabel(DateTime notificationTime, DateTime wallNow) =>
      TimeIndexHelper.formatForecastSlotLabel(
        notificationTime: notificationTime,
        wallNow: wallNow,
        settings: _unitSettings,
        languageCode: locale.languageCode,
      );

  /// Formats when forecast data was last saved on the device.
  String formatUpdatedAt(DateTime updatedAt) => TimeIndexHelper.formatUpdatedAt(
    updatedAt,
    _unitSettings,
    locale.languageCode,
  );

  /// Formats a location wall clock using the user's clock preference.
  String getWallClockFormat(DateTime wallClock) =>
      TimeIndexHelper.formatWallClock(
        wallClock,
        _unitSettings,
        locale.languageCode,
      );

  /// Converts a raw temperature value into a display string.
  String _formatDegree(dynamic degree) {
    final converted = UnitConverter.convertTemperature(degree, _unitSettings);
    if (converted == null) return '';
    return '$converted${UnitConverter.temperatureSuffix(_unitSettings)}';
  }

  /// Converts a wind speed value into a display string with unit.
  String _formatSpeed(int? speed) {
    final formatted = UnitConverter.formatWindSpeed(speed, _unitSettings);
    if (formatted == null) return '';
    return '$formatted ${_t(UnitConverter.windSpeedUnitKey(_unitSettings))}';
  }

  /// Converts a pressure value into a display string with unit.
  String _formatPressure(int? pressure) {
    final formatted = UnitConverter.formatPressure(pressure, _unitSettings);
    if (formatted == null) return '';
    return '$formatted ${_t(UnitConverter.pressureUnitKey(_unitSettings))}';
  }

  /// Converts a visibility value into a display string with unit.
  String _formatVisibility(double? length) {
    final formatted = UnitConverter.formatVisibility(length, _unitSettings);
    if (formatted == null) return '';
    return '$formatted ${_t(UnitConverter.visibilityUnitKey(_unitSettings))}';
  }

  /// Converts a precipitation value into a display string with unit.
  String _formatPrecipitation(double? precipitation) {
    final formatted = UnitConverter.formatPrecipitation(
      precipitation,
      _unitSettings,
    );
    if (formatted == null) return '';
    return '$formatted ${_t(UnitConverter.precipitationUnitKey(_unitSettings))}';
  }

  /// Formats an Open-Meteo ISO or clock string without device timezone shifts.
  String _formatTime(String time) =>
      TimeIndexHelper.formatTime(time, _unitSettings, locale.languageCode);

  @override
  bool operator ==(Object other) =>
      other is StatusData &&
      locale == other.locale &&
      units == other.units &&
      settings.measurements == other.settings.measurements &&
      settings.wind == other.settings.wind &&
      settings.pressure == other.settings.pressure;

  @override
  int get hashCode => Object.hash(
    locale,
    units,
    settings.measurements,
    settings.wind,
    settings.pressure,
  );
}
