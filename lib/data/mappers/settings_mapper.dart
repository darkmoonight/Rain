import 'package:rain/core/config/widget_font.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/app_settings.dart';

/// Missing numeric widget settings from older rows.
const _isarNullLong = -9223372036854775808;

/// Restores a valid widget opacity.
int normalizeWidgetBackgroundOpacity(int value) {
  if (value == _isarNullLong ||
      value < 0 ||
      value > AppConstants.widgetOpacityMax) {
    return AppConstants.widgetOpacityDefault;
  }
  return value;
}

/// Restores a valid widget padding.
int normalizeWidgetPadding(int value) {
  if (value == _isarNullLong ||
      value < 0 ||
      value > AppConstants.widgetPaddingMax) {
    return AppConstants.widgetPaddingDefault;
  }
  return value;
}

/// Restores a known widget font.
String normalizeWidgetFont(String value) => WidgetFont.resolve(value);

/// Maps persisted [Settings] rows to domain [AppSettings].
AppSettings settingsToDomain(Settings s) => AppSettings(
  onboard: s.onboard,
  theme: s.theme,
  location: s.location,
  notifications: s.notifications,
  notificationSound: s.notificationSound,
  notificationWeekdaysMask: s.notificationWeekdaysMask,
  persistentNotification: s.persistentNotification,
  materialColor: s.materialColor,
  colorPalette: s.colorPalette,
  amoledTheme: s.amoledTheme,
  roundDegree: s.roundDegree,
  largeElement: s.largeElement,
  hideMap: s.hideMap,
  hideWeatherCharts: s.hideWeatherCharts,
  radarEnabled: s.radarEnabled,
  radarColorSchemeId: s.radarColorSchemeId,
  radarSmooth: s.radarSmooth,
  radarSnow: s.radarSnow,
  radarArrows: s.radarArrows,
  radarCells: s.radarCells,
  radarLightning: s.radarLightning,
  radarAlerts: s.radarAlerts,
  radarSatellite: s.radarSatellite,
  radarCoverage: s.radarCoverage,
  radarAutoplay: s.radarAutoplay,
  widgetPlaceId: s.widgetPlaceId,
  widgetBackgroundColor: s.widgetBackgroundColor,
  widgetTextColor: s.widgetTextColor,
  widgetBackgroundColorLight: s.widgetBackgroundColorLight,
  widgetBackgroundColorDark: s.widgetBackgroundColorDark,
  widgetTextColorLight: s.widgetTextColorLight,
  widgetTextColorDark: s.widgetTextColorDark,
  widgetBackgroundOpacity: normalizeWidgetBackgroundOpacity(
    s.widgetBackgroundOpacity,
  ),
  widgetPadding: normalizeWidgetPadding(s.widgetPadding),
  widgetFont: normalizeWidgetFont(s.widgetFont),
  measurements: s.measurements,
  degrees: s.degrees,
  wind: s.wind,
  pressure: s.pressure,
  timeformat: s.timeformat,
  appFont: s.appFont,
  weatherIconTheme: s.weatherIconTheme,
  aqiStandard: s.aqiStandard,
  language: s.language,
  timeRange: s.timeRange ?? AppConstants.defaultNotificationIntervalHours,
  timeStart: s.timeStart,
  timeEnd: s.timeEnd,
  weatherCacheVersion: s.weatherCacheVersion,
  notificationChannelVersion: s.notificationChannelVersion,
  clockSkewSeconds: s.clockSkewSeconds,
);

/// Copies domain settings onto an Isar [Settings] row.
void applySettingsToIsar(AppSettings e, Settings s) {
  s.onboard = e.onboard;
  s.theme = e.theme;
  s.location = e.location;
  s.notifications = e.notifications;
  s.notificationSound = e.notificationSound;
  s.notificationWeekdaysMask = e.notificationWeekdaysMask;
  s.persistentNotification = e.persistentNotification;
  s.materialColor = e.materialColor;
  s.colorPalette = e.colorPalette;
  s.amoledTheme = e.amoledTheme;
  s.roundDegree = e.roundDegree;
  s.largeElement = e.largeElement;
  s.hideMap = e.hideMap;
  s.hideWeatherCharts = e.hideWeatherCharts;
  s.radarEnabled = e.radarEnabled;
  s.radarColorSchemeId = e.radarColorSchemeId;
  s.radarSmooth = e.radarSmooth;
  s.radarSnow = e.radarSnow;
  s.radarArrows = e.radarArrows;
  s.radarCells = e.radarCells;
  s.radarLightning = e.radarLightning;
  s.radarAlerts = e.radarAlerts;
  s.radarSatellite = e.radarSatellite;
  s.radarCoverage = e.radarCoverage;
  s.radarAutoplay = e.radarAutoplay;
  s.widgetPlaceId = e.widgetPlaceId;
  s.widgetBackgroundColor = e.widgetBackgroundColor;
  s.widgetTextColor = e.widgetTextColor;
  s.widgetBackgroundColorLight = e.widgetBackgroundColorLight;
  s.widgetBackgroundColorDark = e.widgetBackgroundColorDark;
  s.widgetTextColorLight = e.widgetTextColorLight;
  s.widgetTextColorDark = e.widgetTextColorDark;
  s.widgetBackgroundOpacity = normalizeWidgetBackgroundOpacity(
    e.widgetBackgroundOpacity,
  );
  s.widgetPadding = normalizeWidgetPadding(e.widgetPadding);
  s.widgetFont = normalizeWidgetFont(e.widgetFont);
  s.measurements = e.measurements;
  s.degrees = e.degrees;
  s.wind = e.wind;
  s.pressure = e.pressure;
  s.timeformat = e.timeformat;
  s.appFont = e.appFont;
  s.weatherIconTheme = e.weatherIconTheme;
  s.aqiStandard = e.aqiStandard;
  s.language = e.language;
  s.timeRange = e.timeRange ?? AppConstants.defaultNotificationIntervalHours;
  s.timeStart = e.timeStart;
  s.timeEnd = e.timeEnd;
  s.weatherCacheVersion = e.weatherCacheVersion;
  s.notificationChannelVersion = e.notificationChannelVersion;
  s.clockSkewSeconds = e.clockSkewSeconds;
}

/// Builds an Isar [Settings] row from domain settings.
Settings settingsToIsar(AppSettings e, {Settings? existing}) {
  final s = existing ?? Settings();
  applySettingsToIsar(e, s);
  return s;
}
