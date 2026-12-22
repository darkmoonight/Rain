import 'package:material_ui/material_ui.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/core/weather/unit_converter.dart';
import 'package:rain/core/weather/unit_format.dart';
import 'package:rain/domain/entities/app_settings.dart';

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

  String _t(String key) => trDynamic(key);

  String getDegree(dynamic degree) => _formatDegree(degree);

  String getSpeed(int? speed) => _formatSpeed(speed);

  String getPressure(int? pressure) => _formatPressure(pressure);

  String getVisibility(double? length) => _formatVisibility(length);

  String getPrecipitation(double? precipitation) =>
      _formatPrecipitation(precipitation);

  String getTimeFormat(String time) => _formatTime(time);

  String formatForecastSlotLabel(DateTime notificationTime, DateTime wallNow) =>
      TimeIndexHelper.formatForecastSlotLabel(
        notificationTime: notificationTime,
        wallNow: wallNow,
        settings: _unitSettings,
        languageCode: locale.languageCode,
      );

  String formatUpdatedAt(DateTime updatedAt) => TimeIndexHelper.formatUpdatedAt(
    updatedAt,
    _unitSettings,
    locale.languageCode,
  );

  String getWallClockFormat(DateTime wallClock) =>
      TimeIndexHelper.formatWallClock(
        wallClock,
        _unitSettings,
        locale.languageCode,
      );

  String _formatDegree(dynamic degree) {
    final converted = UnitConverter.convertTemperature(degree, _unitSettings);
    if (converted == null) return '';
    return '$converted${UnitConverter.temperatureSuffix(_unitSettings)}';
  }

  String _formatSpeed(int? speed) {
    final formatted = UnitConverter.formatWindSpeed(speed, _unitSettings);
    if (formatted == null) return '';
    return '$formatted ${_t(UnitConverter.windSpeedUnitKey(_unitSettings))}';
  }

  String _formatPressure(int? pressure) {
    final formatted = UnitConverter.formatPressure(pressure, _unitSettings);
    if (formatted == null) return '';
    return '$formatted ${_t(UnitConverter.pressureUnitKey(_unitSettings))}';
  }

  String _formatVisibility(double? length) {
    final formatted = UnitConverter.formatVisibility(length, _unitSettings);
    if (formatted == null) return '';
    return '$formatted ${_t(UnitConverter.visibilityUnitKey(_unitSettings))}';
  }

  String _formatPrecipitation(double? precipitation) {
    final formatted = UnitConverter.formatPrecipitation(
      precipitation,
      _unitSettings,
    );
    if (formatted == null) return '';
    return '$formatted ${_t(UnitConverter.precipitationUnitKey(_unitSettings))}';
  }

  /// Formats Open-Meteo ISO strings without applying the device timezone.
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
