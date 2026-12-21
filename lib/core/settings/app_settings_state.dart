import 'package:material_ui/material_ui.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/domain/entities/app_settings.dart';
import 'package:rain/i18n/locale_utils.dart';
import 'package:rain/i18n/strings.g.dart';

/// In-memory snapshot of user-facing app settings for UI and services.
class AppSettingsState {
  const AppSettingsState({
    this.amoledTheme = false,
    this.materialColor = false,
    this.roundDegree = false,
    this.largeElement = false,
    this.locale = const Locale('en', 'US'),
    this.theme = 'system',
    this.appFont = 'ubuntu',
    this.colorPalette = 'purple',
    this.timeRange = AppConstants.defaultNotificationIntervalHours,
    this.timeStart = AppConstants.defaultNotificationTimeStart,
    this.timeEnd = AppConstants.defaultNotificationTimeEnd,
    this.widgetBackgroundColorLight = '',
    this.widgetBackgroundColorDark = '',
    this.widgetTextColorLight = '',
    this.widgetTextColorDark = '',
  });

  final bool amoledTheme;
  final bool materialColor;
  final bool roundDegree;
  final bool largeElement;
  final Locale locale;
  final String theme;
  final String appFont;
  final String colorPalette;
  final int timeRange;
  final String timeStart;
  final String timeEnd;
  final String widgetBackgroundColorLight;
  final String widgetBackgroundColorDark;
  final String widgetTextColorLight;
  final String widgetTextColorDark;

  /// [ThemeMode] derived from the persisted [theme] key.
  ThemeMode get themeMode {
    switch (theme) {
      case 'system':
        return ThemeMode.system;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.light;
    }
  }

  /// Returns a copy with selectively replaced theme, locale, widget, and notification fields.
  AppSettingsState copyWith({
    bool? amoledTheme,
    bool? materialColor,
    bool? roundDegree,
    bool? largeElement,
    Locale? locale,
    String? theme,
    String? appFont,
    String? colorPalette,
    int? timeRange,
    String? timeStart,
    String? timeEnd,
    String? widgetBackgroundColorLight,
    String? widgetBackgroundColorDark,
    String? widgetTextColorLight,
    String? widgetTextColorDark,
  }) => AppSettingsState(
    amoledTheme: amoledTheme ?? this.amoledTheme,
    materialColor: materialColor ?? this.materialColor,
    roundDegree: roundDegree ?? this.roundDegree,
    largeElement: largeElement ?? this.largeElement,
    locale: locale ?? this.locale,
    theme: theme ?? this.theme,
    appFont: appFont ?? this.appFont,
    colorPalette: colorPalette ?? this.colorPalette,
    timeRange: timeRange ?? this.timeRange,
    timeStart: timeStart ?? this.timeStart,
    timeEnd: timeEnd ?? this.timeEnd,
    widgetBackgroundColorLight:
        widgetBackgroundColorLight ?? this.widgetBackgroundColorLight,
    widgetBackgroundColorDark:
        widgetBackgroundColorDark ?? this.widgetBackgroundColorDark,
    widgetTextColorLight: widgetTextColorLight ?? this.widgetTextColorLight,
    widgetTextColorDark: widgetTextColorDark ?? this.widgetTextColorDark,
  );

  /// Builds the live snapshot from domain [AppSettings].
  factory AppSettingsState.fromAppSettings(AppSettings settings) {
    final locale = appLocaleFromLanguageCode(settings.language).flutterLocale;
    final rawRange =
        settings.timeRange ?? AppConstants.defaultNotificationIntervalHours;
    final timeRange = rawRange.clamp(
      AppConstants.minNotificationIntervalHours,
      AppConstants.maxNotificationIntervalHours,
    );
    return AppSettingsState(
      amoledTheme: settings.amoledTheme,
      materialColor: settings.materialColor,
      roundDegree: settings.roundDegree,
      largeElement: settings.largeElement,
      locale: locale,
      theme: settings.theme ?? 'system',
      appFont: settings.appFont,
      colorPalette: settings.colorPalette,
      timeRange: timeRange,
      timeStart:
          settings.timeStart ?? AppConstants.defaultNotificationTimeStart,
      timeEnd: settings.timeEnd ?? AppConstants.defaultNotificationTimeEnd,
      widgetBackgroundColorLight: settings.widgetBackgroundColorLight ?? '',
      widgetBackgroundColorDark: settings.widgetBackgroundColorDark ?? '',
      widgetTextColorLight: settings.widgetTextColorLight ?? '',
      widgetTextColorDark: settings.widgetTextColorDark ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettingsState &&
      amoledTheme == other.amoledTheme &&
      materialColor == other.materialColor &&
      roundDegree == other.roundDegree &&
      largeElement == other.largeElement &&
      locale == other.locale &&
      theme == other.theme &&
      appFont == other.appFont &&
      colorPalette == other.colorPalette &&
      timeRange == other.timeRange &&
      timeStart == other.timeStart &&
      timeEnd == other.timeEnd &&
      widgetBackgroundColorLight == other.widgetBackgroundColorLight &&
      widgetBackgroundColorDark == other.widgetBackgroundColorDark &&
      widgetTextColorLight == other.widgetTextColorLight &&
      widgetTextColorDark == other.widgetTextColorDark;

  @override
  int get hashCode => Object.hash(
    amoledTheme,
    materialColor,
    roundDegree,
    largeElement,
    locale,
    theme,
    appFont,
    colorPalette,
    timeRange,
    timeStart,
    timeEnd,
    widgetBackgroundColorLight,
    widgetBackgroundColorDark,
    widgetTextColorLight,
    widgetTextColorDark,
  );
}
