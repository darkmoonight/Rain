// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSettings {

 bool get onboard; String? get theme; bool get location; bool get notifications; bool get notificationSound; int? get notificationWeekdaysMask; bool get persistentNotification; bool get materialColor; String get colorPalette; bool get amoledTheme; bool get roundDegree; bool get largeElement; bool get hideMap; bool get hideWeatherCharts;/// LibreWXR map overlay preferences (persisted across launches).
 bool get radarEnabled; int get radarColorSchemeId; bool get radarSmooth; bool get radarSnow; bool get radarArrows; bool get radarCells; bool get radarLightning; bool get radarAlerts; bool get radarSatellite; bool get radarCoverage; bool get radarAutoplay;/// Isar [WeatherCard] id for home widgets; null = main location.
 int? get widgetPlaceId; String? get widgetBackgroundColor; String? get widgetTextColor; String? get widgetBackgroundColorLight; String? get widgetBackgroundColorDark; String? get widgetTextColorLight; String? get widgetTextColorDark; int get widgetBackgroundOpacity; int get widgetPadding; String get widgetFont; String get measurements; String get degrees; String get wind; String get pressure; String get timeformat; String get appFont; String get weatherIconTheme; String get aqiStandard; String? get language; int? get timeRange; String? get timeStart; String? get timeEnd; int get weatherCacheVersion; int get notificationChannelVersion; int get clockSkewSeconds;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.onboard, _this.onboard) || other.onboard == _this.onboard)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.notifications, _this.notifications) || other.notifications == _this.notifications)&&(identical(other.notificationSound, _this.notificationSound) || other.notificationSound == _this.notificationSound)&&(identical(other.notificationWeekdaysMask, _this.notificationWeekdaysMask) || other.notificationWeekdaysMask == _this.notificationWeekdaysMask)&&(identical(other.persistentNotification, _this.persistentNotification) || other.persistentNotification == _this.persistentNotification)&&(identical(other.materialColor, _this.materialColor) || other.materialColor == _this.materialColor)&&(identical(other.colorPalette, _this.colorPalette) || other.colorPalette == _this.colorPalette)&&(identical(other.amoledTheme, _this.amoledTheme) || other.amoledTheme == _this.amoledTheme)&&(identical(other.roundDegree, _this.roundDegree) || other.roundDegree == _this.roundDegree)&&(identical(other.largeElement, _this.largeElement) || other.largeElement == _this.largeElement)&&(identical(other.hideMap, _this.hideMap) || other.hideMap == _this.hideMap)&&(identical(other.hideWeatherCharts, _this.hideWeatherCharts) || other.hideWeatherCharts == _this.hideWeatherCharts)&&(identical(other.radarEnabled, _this.radarEnabled) || other.radarEnabled == _this.radarEnabled)&&(identical(other.radarColorSchemeId, _this.radarColorSchemeId) || other.radarColorSchemeId == _this.radarColorSchemeId)&&(identical(other.radarSmooth, _this.radarSmooth) || other.radarSmooth == _this.radarSmooth)&&(identical(other.radarSnow, _this.radarSnow) || other.radarSnow == _this.radarSnow)&&(identical(other.radarArrows, _this.radarArrows) || other.radarArrows == _this.radarArrows)&&(identical(other.radarCells, _this.radarCells) || other.radarCells == _this.radarCells)&&(identical(other.radarLightning, _this.radarLightning) || other.radarLightning == _this.radarLightning)&&(identical(other.radarAlerts, _this.radarAlerts) || other.radarAlerts == _this.radarAlerts)&&(identical(other.radarSatellite, _this.radarSatellite) || other.radarSatellite == _this.radarSatellite)&&(identical(other.radarCoverage, _this.radarCoverage) || other.radarCoverage == _this.radarCoverage)&&(identical(other.radarAutoplay, _this.radarAutoplay) || other.radarAutoplay == _this.radarAutoplay)&&(identical(other.widgetPlaceId, _this.widgetPlaceId) || other.widgetPlaceId == _this.widgetPlaceId)&&(identical(other.widgetBackgroundColor, _this.widgetBackgroundColor) || other.widgetBackgroundColor == _this.widgetBackgroundColor)&&(identical(other.widgetTextColor, _this.widgetTextColor) || other.widgetTextColor == _this.widgetTextColor)&&(identical(other.widgetBackgroundColorLight, _this.widgetBackgroundColorLight) || other.widgetBackgroundColorLight == _this.widgetBackgroundColorLight)&&(identical(other.widgetBackgroundColorDark, _this.widgetBackgroundColorDark) || other.widgetBackgroundColorDark == _this.widgetBackgroundColorDark)&&(identical(other.widgetTextColorLight, _this.widgetTextColorLight) || other.widgetTextColorLight == _this.widgetTextColorLight)&&(identical(other.widgetTextColorDark, _this.widgetTextColorDark) || other.widgetTextColorDark == _this.widgetTextColorDark)&&(identical(other.widgetBackgroundOpacity, _this.widgetBackgroundOpacity) || other.widgetBackgroundOpacity == _this.widgetBackgroundOpacity)&&(identical(other.widgetPadding, _this.widgetPadding) || other.widgetPadding == _this.widgetPadding)&&(identical(other.widgetFont, _this.widgetFont) || other.widgetFont == _this.widgetFont)&&(identical(other.measurements, _this.measurements) || other.measurements == _this.measurements)&&(identical(other.degrees, _this.degrees) || other.degrees == _this.degrees)&&(identical(other.wind, _this.wind) || other.wind == _this.wind)&&(identical(other.pressure, _this.pressure) || other.pressure == _this.pressure)&&(identical(other.timeformat, _this.timeformat) || other.timeformat == _this.timeformat)&&(identical(other.appFont, _this.appFont) || other.appFont == _this.appFont)&&(identical(other.weatherIconTheme, _this.weatherIconTheme) || other.weatherIconTheme == _this.weatherIconTheme)&&(identical(other.aqiStandard, _this.aqiStandard) || other.aqiStandard == _this.aqiStandard)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.timeRange, _this.timeRange) || other.timeRange == _this.timeRange)&&(identical(other.timeStart, _this.timeStart) || other.timeStart == _this.timeStart)&&(identical(other.timeEnd, _this.timeEnd) || other.timeEnd == _this.timeEnd)&&(identical(other.weatherCacheVersion, _this.weatherCacheVersion) || other.weatherCacheVersion == _this.weatherCacheVersion)&&(identical(other.notificationChannelVersion, _this.notificationChannelVersion) || other.notificationChannelVersion == _this.notificationChannelVersion)&&(identical(other.clockSkewSeconds, _this.clockSkewSeconds) || other.clockSkewSeconds == _this.clockSkewSeconds));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hashAll([runtimeType,_this.onboard,_this.theme,_this.location,_this.notifications,_this.notificationSound,_this.notificationWeekdaysMask,_this.persistentNotification,_this.materialColor,_this.colorPalette,_this.amoledTheme,_this.roundDegree,_this.largeElement,_this.hideMap,_this.hideWeatherCharts,_this.radarEnabled,_this.radarColorSchemeId,_this.radarSmooth,_this.radarSnow,_this.radarArrows,_this.radarCells,_this.radarLightning,_this.radarAlerts,_this.radarSatellite,_this.radarCoverage,_this.radarAutoplay,_this.widgetPlaceId,_this.widgetBackgroundColor,_this.widgetTextColor,_this.widgetBackgroundColorLight,_this.widgetBackgroundColorDark,_this.widgetTextColorLight,_this.widgetTextColorDark,_this.widgetBackgroundOpacity,_this.widgetPadding,_this.widgetFont,_this.measurements,_this.degrees,_this.wind,_this.pressure,_this.timeformat,_this.appFont,_this.weatherIconTheme,_this.aqiStandard,_this.language,_this.timeRange,_this.timeStart,_this.timeEnd,_this.weatherCacheVersion,_this.notificationChannelVersion,_this.clockSkewSeconds]);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(onboard: ${_this.onboard}, theme: ${_this.theme}, location: ${_this.location}, notifications: ${_this.notifications}, notificationSound: ${_this.notificationSound}, notificationWeekdaysMask: ${_this.notificationWeekdaysMask}, persistentNotification: ${_this.persistentNotification}, materialColor: ${_this.materialColor}, colorPalette: ${_this.colorPalette}, amoledTheme: ${_this.amoledTheme}, roundDegree: ${_this.roundDegree}, largeElement: ${_this.largeElement}, hideMap: ${_this.hideMap}, hideWeatherCharts: ${_this.hideWeatherCharts}, radarEnabled: ${_this.radarEnabled}, radarColorSchemeId: ${_this.radarColorSchemeId}, radarSmooth: ${_this.radarSmooth}, radarSnow: ${_this.radarSnow}, radarArrows: ${_this.radarArrows}, radarCells: ${_this.radarCells}, radarLightning: ${_this.radarLightning}, radarAlerts: ${_this.radarAlerts}, radarSatellite: ${_this.radarSatellite}, radarCoverage: ${_this.radarCoverage}, radarAutoplay: ${_this.radarAutoplay}, widgetPlaceId: ${_this.widgetPlaceId}, widgetBackgroundColor: ${_this.widgetBackgroundColor}, widgetTextColor: ${_this.widgetTextColor}, widgetBackgroundColorLight: ${_this.widgetBackgroundColorLight}, widgetBackgroundColorDark: ${_this.widgetBackgroundColorDark}, widgetTextColorLight: ${_this.widgetTextColorLight}, widgetTextColorDark: ${_this.widgetTextColorDark}, widgetBackgroundOpacity: ${_this.widgetBackgroundOpacity}, widgetPadding: ${_this.widgetPadding}, widgetFont: ${_this.widgetFont}, measurements: ${_this.measurements}, degrees: ${_this.degrees}, wind: ${_this.wind}, pressure: ${_this.pressure}, timeformat: ${_this.timeformat}, appFont: ${_this.appFont}, weatherIconTheme: ${_this.weatherIconTheme}, aqiStandard: ${_this.aqiStandard}, language: ${_this.language}, timeRange: ${_this.timeRange}, timeStart: ${_this.timeStart}, timeEnd: ${_this.timeEnd}, weatherCacheVersion: ${_this.weatherCacheVersion}, notificationChannelVersion: ${_this.notificationChannelVersion}, clockSkewSeconds: ${_this.clockSkewSeconds})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 bool onboard, String? theme, bool location, bool notifications, bool notificationSound, int? notificationWeekdaysMask, bool persistentNotification, bool materialColor, String colorPalette, bool amoledTheme, bool roundDegree, bool largeElement, bool hideMap, bool hideWeatherCharts, bool radarEnabled, int radarColorSchemeId, bool radarSmooth, bool radarSnow, bool radarArrows, bool radarCells, bool radarLightning, bool radarAlerts, bool radarSatellite, bool radarCoverage, bool radarAutoplay, int? widgetPlaceId, String? widgetBackgroundColor, String? widgetTextColor, String? widgetBackgroundColorLight, String? widgetBackgroundColorDark, String? widgetTextColorLight, String? widgetTextColorDark, int widgetBackgroundOpacity, int widgetPadding, String widgetFont, String measurements, String degrees, String wind, String pressure, String timeformat, String appFont, String weatherIconTheme, String aqiStandard, String? language, int? timeRange, String? timeStart, String? timeEnd, int weatherCacheVersion, int notificationChannelVersion, int clockSkewSeconds
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? onboard = null,Object? theme = freezed,Object? location = null,Object? notifications = null,Object? notificationSound = null,Object? notificationWeekdaysMask = freezed,Object? persistentNotification = null,Object? materialColor = null,Object? colorPalette = null,Object? amoledTheme = null,Object? roundDegree = null,Object? largeElement = null,Object? hideMap = null,Object? hideWeatherCharts = null,Object? radarEnabled = null,Object? radarColorSchemeId = null,Object? radarSmooth = null,Object? radarSnow = null,Object? radarArrows = null,Object? radarCells = null,Object? radarLightning = null,Object? radarAlerts = null,Object? radarSatellite = null,Object? radarCoverage = null,Object? radarAutoplay = null,Object? widgetPlaceId = freezed,Object? widgetBackgroundColor = freezed,Object? widgetTextColor = freezed,Object? widgetBackgroundColorLight = freezed,Object? widgetBackgroundColorDark = freezed,Object? widgetTextColorLight = freezed,Object? widgetTextColorDark = freezed,Object? widgetBackgroundOpacity = null,Object? widgetPadding = null,Object? widgetFont = null,Object? measurements = null,Object? degrees = null,Object? wind = null,Object? pressure = null,Object? timeformat = null,Object? appFont = null,Object? weatherIconTheme = null,Object? aqiStandard = null,Object? language = freezed,Object? timeRange = freezed,Object? timeStart = freezed,Object? timeEnd = freezed,Object? weatherCacheVersion = null,Object? notificationChannelVersion = null,Object? clockSkewSeconds = null,}) {
  return _then(AppSettings(
onboard: null == onboard ? _self.onboard : onboard // ignore: cast_nullable_to_non_nullable
as bool,theme: freezed == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String?,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as bool,notifications: null == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as bool,notificationSound: null == notificationSound ? _self.notificationSound : notificationSound // ignore: cast_nullable_to_non_nullable
as bool,notificationWeekdaysMask: freezed == notificationWeekdaysMask ? _self.notificationWeekdaysMask : notificationWeekdaysMask // ignore: cast_nullable_to_non_nullable
as int?,persistentNotification: null == persistentNotification ? _self.persistentNotification : persistentNotification // ignore: cast_nullable_to_non_nullable
as bool,materialColor: null == materialColor ? _self.materialColor : materialColor // ignore: cast_nullable_to_non_nullable
as bool,colorPalette: null == colorPalette ? _self.colorPalette : colorPalette // ignore: cast_nullable_to_non_nullable
as String,amoledTheme: null == amoledTheme ? _self.amoledTheme : amoledTheme // ignore: cast_nullable_to_non_nullable
as bool,roundDegree: null == roundDegree ? _self.roundDegree : roundDegree // ignore: cast_nullable_to_non_nullable
as bool,largeElement: null == largeElement ? _self.largeElement : largeElement // ignore: cast_nullable_to_non_nullable
as bool,hideMap: null == hideMap ? _self.hideMap : hideMap // ignore: cast_nullable_to_non_nullable
as bool,hideWeatherCharts: null == hideWeatherCharts ? _self.hideWeatherCharts : hideWeatherCharts // ignore: cast_nullable_to_non_nullable
as bool,radarEnabled: null == radarEnabled ? _self.radarEnabled : radarEnabled // ignore: cast_nullable_to_non_nullable
as bool,radarColorSchemeId: null == radarColorSchemeId ? _self.radarColorSchemeId : radarColorSchemeId // ignore: cast_nullable_to_non_nullable
as int,radarSmooth: null == radarSmooth ? _self.radarSmooth : radarSmooth // ignore: cast_nullable_to_non_nullable
as bool,radarSnow: null == radarSnow ? _self.radarSnow : radarSnow // ignore: cast_nullable_to_non_nullable
as bool,radarArrows: null == radarArrows ? _self.radarArrows : radarArrows // ignore: cast_nullable_to_non_nullable
as bool,radarCells: null == radarCells ? _self.radarCells : radarCells // ignore: cast_nullable_to_non_nullable
as bool,radarLightning: null == radarLightning ? _self.radarLightning : radarLightning // ignore: cast_nullable_to_non_nullable
as bool,radarAlerts: null == radarAlerts ? _self.radarAlerts : radarAlerts // ignore: cast_nullable_to_non_nullable
as bool,radarSatellite: null == radarSatellite ? _self.radarSatellite : radarSatellite // ignore: cast_nullable_to_non_nullable
as bool,radarCoverage: null == radarCoverage ? _self.radarCoverage : radarCoverage // ignore: cast_nullable_to_non_nullable
as bool,radarAutoplay: null == radarAutoplay ? _self.radarAutoplay : radarAutoplay // ignore: cast_nullable_to_non_nullable
as bool,widgetPlaceId: freezed == widgetPlaceId ? _self.widgetPlaceId : widgetPlaceId // ignore: cast_nullable_to_non_nullable
as int?,widgetBackgroundColor: freezed == widgetBackgroundColor ? _self.widgetBackgroundColor : widgetBackgroundColor // ignore: cast_nullable_to_non_nullable
as String?,widgetTextColor: freezed == widgetTextColor ? _self.widgetTextColor : widgetTextColor // ignore: cast_nullable_to_non_nullable
as String?,widgetBackgroundColorLight: freezed == widgetBackgroundColorLight ? _self.widgetBackgroundColorLight : widgetBackgroundColorLight // ignore: cast_nullable_to_non_nullable
as String?,widgetBackgroundColorDark: freezed == widgetBackgroundColorDark ? _self.widgetBackgroundColorDark : widgetBackgroundColorDark // ignore: cast_nullable_to_non_nullable
as String?,widgetTextColorLight: freezed == widgetTextColorLight ? _self.widgetTextColorLight : widgetTextColorLight // ignore: cast_nullable_to_non_nullable
as String?,widgetTextColorDark: freezed == widgetTextColorDark ? _self.widgetTextColorDark : widgetTextColorDark // ignore: cast_nullable_to_non_nullable
as String?,widgetBackgroundOpacity: null == widgetBackgroundOpacity ? _self.widgetBackgroundOpacity : widgetBackgroundOpacity // ignore: cast_nullable_to_non_nullable
as int,widgetPadding: null == widgetPadding ? _self.widgetPadding : widgetPadding // ignore: cast_nullable_to_non_nullable
as int,widgetFont: null == widgetFont ? _self.widgetFont : widgetFont // ignore: cast_nullable_to_non_nullable
as String,measurements: null == measurements ? _self.measurements : measurements // ignore: cast_nullable_to_non_nullable
as String,degrees: null == degrees ? _self.degrees : degrees // ignore: cast_nullable_to_non_nullable
as String,wind: null == wind ? _self.wind : wind // ignore: cast_nullable_to_non_nullable
as String,pressure: null == pressure ? _self.pressure : pressure // ignore: cast_nullable_to_non_nullable
as String,timeformat: null == timeformat ? _self.timeformat : timeformat // ignore: cast_nullable_to_non_nullable
as String,appFont: null == appFont ? _self.appFont : appFont // ignore: cast_nullable_to_non_nullable
as String,weatherIconTheme: null == weatherIconTheme ? _self.weatherIconTheme : weatherIconTheme // ignore: cast_nullable_to_non_nullable
as String,aqiStandard: null == aqiStandard ? _self.aqiStandard : aqiStandard // ignore: cast_nullable_to_non_nullable
as String,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,timeRange: freezed == timeRange ? _self.timeRange : timeRange // ignore: cast_nullable_to_non_nullable
as int?,timeStart: freezed == timeStart ? _self.timeStart : timeStart // ignore: cast_nullable_to_non_nullable
as String?,timeEnd: freezed == timeEnd ? _self.timeEnd : timeEnd // ignore: cast_nullable_to_non_nullable
as String?,weatherCacheVersion: null == weatherCacheVersion ? _self.weatherCacheVersion : weatherCacheVersion // ignore: cast_nullable_to_non_nullable
as int,notificationChannelVersion: null == notificationChannelVersion ? _self.notificationChannelVersion : notificationChannelVersion // ignore: cast_nullable_to_non_nullable
as int,clockSkewSeconds: null == clockSkewSeconds ? _self.clockSkewSeconds : clockSkewSeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool onboard,  String? theme,  bool location,  bool notifications,  bool notificationSound,  int? notificationWeekdaysMask,  bool persistentNotification,  bool materialColor,  String colorPalette,  bool amoledTheme,  bool roundDegree,  bool largeElement,  bool hideMap,  bool hideWeatherCharts,  bool radarEnabled,  int radarColorSchemeId,  bool radarSmooth,  bool radarSnow,  bool radarArrows,  bool radarCells,  bool radarLightning,  bool radarAlerts,  bool radarSatellite,  bool radarCoverage,  bool radarAutoplay,  int? widgetPlaceId,  String? widgetBackgroundColor,  String? widgetTextColor,  String? widgetBackgroundColorLight,  String? widgetBackgroundColorDark,  String? widgetTextColorLight,  String? widgetTextColorDark,  int widgetBackgroundOpacity,  int widgetPadding,  String widgetFont,  String measurements,  String degrees,  String wind,  String pressure,  String timeformat,  String appFont,  String weatherIconTheme,  String aqiStandard,  String? language,  int? timeRange,  String? timeStart,  String? timeEnd,  int weatherCacheVersion,  int notificationChannelVersion,  int clockSkewSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.onboard,_that.theme,_that.location,_that.notifications,_that.notificationSound,_that.notificationWeekdaysMask,_that.persistentNotification,_that.materialColor,_that.colorPalette,_that.amoledTheme,_that.roundDegree,_that.largeElement,_that.hideMap,_that.hideWeatherCharts,_that.radarEnabled,_that.radarColorSchemeId,_that.radarSmooth,_that.radarSnow,_that.radarArrows,_that.radarCells,_that.radarLightning,_that.radarAlerts,_that.radarSatellite,_that.radarCoverage,_that.radarAutoplay,_that.widgetPlaceId,_that.widgetBackgroundColor,_that.widgetTextColor,_that.widgetBackgroundColorLight,_that.widgetBackgroundColorDark,_that.widgetTextColorLight,_that.widgetTextColorDark,_that.widgetBackgroundOpacity,_that.widgetPadding,_that.widgetFont,_that.measurements,_that.degrees,_that.wind,_that.pressure,_that.timeformat,_that.appFont,_that.weatherIconTheme,_that.aqiStandard,_that.language,_that.timeRange,_that.timeStart,_that.timeEnd,_that.weatherCacheVersion,_that.notificationChannelVersion,_that.clockSkewSeconds);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool onboard,  String? theme,  bool location,  bool notifications,  bool notificationSound,  int? notificationWeekdaysMask,  bool persistentNotification,  bool materialColor,  String colorPalette,  bool amoledTheme,  bool roundDegree,  bool largeElement,  bool hideMap,  bool hideWeatherCharts,  bool radarEnabled,  int radarColorSchemeId,  bool radarSmooth,  bool radarSnow,  bool radarArrows,  bool radarCells,  bool radarLightning,  bool radarAlerts,  bool radarSatellite,  bool radarCoverage,  bool radarAutoplay,  int? widgetPlaceId,  String? widgetBackgroundColor,  String? widgetTextColor,  String? widgetBackgroundColorLight,  String? widgetBackgroundColorDark,  String? widgetTextColorLight,  String? widgetTextColorDark,  int widgetBackgroundOpacity,  int widgetPadding,  String widgetFont,  String measurements,  String degrees,  String wind,  String pressure,  String timeformat,  String appFont,  String weatherIconTheme,  String aqiStandard,  String? language,  int? timeRange,  String? timeStart,  String? timeEnd,  int weatherCacheVersion,  int notificationChannelVersion,  int clockSkewSeconds)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.onboard,_that.theme,_that.location,_that.notifications,_that.notificationSound,_that.notificationWeekdaysMask,_that.persistentNotification,_that.materialColor,_that.colorPalette,_that.amoledTheme,_that.roundDegree,_that.largeElement,_that.hideMap,_that.hideWeatherCharts,_that.radarEnabled,_that.radarColorSchemeId,_that.radarSmooth,_that.radarSnow,_that.radarArrows,_that.radarCells,_that.radarLightning,_that.radarAlerts,_that.radarSatellite,_that.radarCoverage,_that.radarAutoplay,_that.widgetPlaceId,_that.widgetBackgroundColor,_that.widgetTextColor,_that.widgetBackgroundColorLight,_that.widgetBackgroundColorDark,_that.widgetTextColorLight,_that.widgetTextColorDark,_that.widgetBackgroundOpacity,_that.widgetPadding,_that.widgetFont,_that.measurements,_that.degrees,_that.wind,_that.pressure,_that.timeformat,_that.appFont,_that.weatherIconTheme,_that.aqiStandard,_that.language,_that.timeRange,_that.timeStart,_that.timeEnd,_that.weatherCacheVersion,_that.notificationChannelVersion,_that.clockSkewSeconds);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool onboard,  String? theme,  bool location,  bool notifications,  bool notificationSound,  int? notificationWeekdaysMask,  bool persistentNotification,  bool materialColor,  String colorPalette,  bool amoledTheme,  bool roundDegree,  bool largeElement,  bool hideMap,  bool hideWeatherCharts,  bool radarEnabled,  int radarColorSchemeId,  bool radarSmooth,  bool radarSnow,  bool radarArrows,  bool radarCells,  bool radarLightning,  bool radarAlerts,  bool radarSatellite,  bool radarCoverage,  bool radarAutoplay,  int? widgetPlaceId,  String? widgetBackgroundColor,  String? widgetTextColor,  String? widgetBackgroundColorLight,  String? widgetBackgroundColorDark,  String? widgetTextColorLight,  String? widgetTextColorDark,  int widgetBackgroundOpacity,  int widgetPadding,  String widgetFont,  String measurements,  String degrees,  String wind,  String pressure,  String timeformat,  String appFont,  String weatherIconTheme,  String aqiStandard,  String? language,  int? timeRange,  String? timeStart,  String? timeEnd,  int weatherCacheVersion,  int notificationChannelVersion,  int clockSkewSeconds)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.onboard,_that.theme,_that.location,_that.notifications,_that.notificationSound,_that.notificationWeekdaysMask,_that.persistentNotification,_that.materialColor,_that.colorPalette,_that.amoledTheme,_that.roundDegree,_that.largeElement,_that.hideMap,_that.hideWeatherCharts,_that.radarEnabled,_that.radarColorSchemeId,_that.radarSmooth,_that.radarSnow,_that.radarArrows,_that.radarCells,_that.radarLightning,_that.radarAlerts,_that.radarSatellite,_that.radarCoverage,_that.radarAutoplay,_that.widgetPlaceId,_that.widgetBackgroundColor,_that.widgetTextColor,_that.widgetBackgroundColorLight,_that.widgetBackgroundColorDark,_that.widgetTextColorLight,_that.widgetTextColorDark,_that.widgetBackgroundOpacity,_that.widgetPadding,_that.widgetFont,_that.measurements,_that.degrees,_that.wind,_that.pressure,_that.timeformat,_that.appFont,_that.weatherIconTheme,_that.aqiStandard,_that.language,_that.timeRange,_that.timeStart,_that.timeEnd,_that.weatherCacheVersion,_that.notificationChannelVersion,_that.clockSkewSeconds);case _:
  return null;

}
}

}

/// @nodoc


class _AppSettings implements AppSettings {
  const _AppSettings({this.onboard = false, this.theme = 'system', this.location = false, this.notifications = false, this.notificationSound = false, this.notificationWeekdaysMask, this.persistentNotification = false, this.materialColor = false, this.colorPalette = 'purple', this.amoledTheme = false, this.roundDegree = false, this.largeElement = false, this.hideMap = false, this.hideWeatherCharts = false, this.radarEnabled = false, this.radarColorSchemeId = 2, this.radarSmooth = true, this.radarSnow = true, this.radarArrows = false, this.radarCells = false, this.radarLightning = false, this.radarAlerts = false, this.radarSatellite = false, this.radarCoverage = false, this.radarAutoplay = false, this.widgetPlaceId, this.widgetBackgroundColor, this.widgetTextColor, this.widgetBackgroundColorLight, this.widgetBackgroundColorDark, this.widgetTextColorLight, this.widgetTextColorDark, this.widgetBackgroundOpacity = AppConstants.widgetOpacityDefault, this.widgetPadding = AppConstants.widgetPaddingDefault, this.widgetFont = WidgetFont.defaultId, this.measurements = 'metric', this.degrees = 'celsius', this.wind = 'kph', this.pressure = 'hPa', this.timeformat = '24', this.appFont = 'ubuntu', this.weatherIconTheme = 'classic', this.aqiStandard = 'european', this.language, this.timeRange, this.timeStart, this.timeEnd, this.weatherCacheVersion = 0, this.notificationChannelVersion = 0, this.clockSkewSeconds = 0});
  

@override@JsonKey() final  bool onboard;
@override@JsonKey() final  String? theme;
@override@JsonKey() final  bool location;
@override@JsonKey() final  bool notifications;
@override@JsonKey() final  bool notificationSound;
@override final  int? notificationWeekdaysMask;
@override@JsonKey() final  bool persistentNotification;
@override@JsonKey() final  bool materialColor;
@override@JsonKey() final  String colorPalette;
@override@JsonKey() final  bool amoledTheme;
@override@JsonKey() final  bool roundDegree;
@override@JsonKey() final  bool largeElement;
@override@JsonKey() final  bool hideMap;
@override@JsonKey() final  bool hideWeatherCharts;
/// LibreWXR map overlay preferences (persisted across launches).
@override@JsonKey() final  bool radarEnabled;
@override@JsonKey() final  int radarColorSchemeId;
@override@JsonKey() final  bool radarSmooth;
@override@JsonKey() final  bool radarSnow;
@override@JsonKey() final  bool radarArrows;
@override@JsonKey() final  bool radarCells;
@override@JsonKey() final  bool radarLightning;
@override@JsonKey() final  bool radarAlerts;
@override@JsonKey() final  bool radarSatellite;
@override@JsonKey() final  bool radarCoverage;
@override@JsonKey() final  bool radarAutoplay;
/// Isar [WeatherCard] id for home widgets; null = main location.
@override final  int? widgetPlaceId;
@override final  String? widgetBackgroundColor;
@override final  String? widgetTextColor;
@override final  String? widgetBackgroundColorLight;
@override final  String? widgetBackgroundColorDark;
@override final  String? widgetTextColorLight;
@override final  String? widgetTextColorDark;
@override@JsonKey() final  int widgetBackgroundOpacity;
@override@JsonKey() final  int widgetPadding;
@override@JsonKey() final  String widgetFont;
@override@JsonKey() final  String measurements;
@override@JsonKey() final  String degrees;
@override@JsonKey() final  String wind;
@override@JsonKey() final  String pressure;
@override@JsonKey() final  String timeformat;
@override@JsonKey() final  String appFont;
@override@JsonKey() final  String weatherIconTheme;
@override@JsonKey() final  String aqiStandard;
@override final  String? language;
@override final  int? timeRange;
@override final  String? timeStart;
@override final  String? timeEnd;
@override@JsonKey() final  int weatherCacheVersion;
@override@JsonKey() final  int notificationChannelVersion;
@override@JsonKey() final  int clockSkewSeconds;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.onboard, onboard) || other.onboard == onboard)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.location, location) || other.location == location)&&(identical(other.notifications, notifications) || other.notifications == notifications)&&(identical(other.notificationSound, notificationSound) || other.notificationSound == notificationSound)&&(identical(other.notificationWeekdaysMask, notificationWeekdaysMask) || other.notificationWeekdaysMask == notificationWeekdaysMask)&&(identical(other.persistentNotification, persistentNotification) || other.persistentNotification == persistentNotification)&&(identical(other.materialColor, materialColor) || other.materialColor == materialColor)&&(identical(other.colorPalette, colorPalette) || other.colorPalette == colorPalette)&&(identical(other.amoledTheme, amoledTheme) || other.amoledTheme == amoledTheme)&&(identical(other.roundDegree, roundDegree) || other.roundDegree == roundDegree)&&(identical(other.largeElement, largeElement) || other.largeElement == largeElement)&&(identical(other.hideMap, hideMap) || other.hideMap == hideMap)&&(identical(other.hideWeatherCharts, hideWeatherCharts) || other.hideWeatherCharts == hideWeatherCharts)&&(identical(other.radarEnabled, radarEnabled) || other.radarEnabled == radarEnabled)&&(identical(other.radarColorSchemeId, radarColorSchemeId) || other.radarColorSchemeId == radarColorSchemeId)&&(identical(other.radarSmooth, radarSmooth) || other.radarSmooth == radarSmooth)&&(identical(other.radarSnow, radarSnow) || other.radarSnow == radarSnow)&&(identical(other.radarArrows, radarArrows) || other.radarArrows == radarArrows)&&(identical(other.radarCells, radarCells) || other.radarCells == radarCells)&&(identical(other.radarLightning, radarLightning) || other.radarLightning == radarLightning)&&(identical(other.radarAlerts, radarAlerts) || other.radarAlerts == radarAlerts)&&(identical(other.radarSatellite, radarSatellite) || other.radarSatellite == radarSatellite)&&(identical(other.radarCoverage, radarCoverage) || other.radarCoverage == radarCoverage)&&(identical(other.radarAutoplay, radarAutoplay) || other.radarAutoplay == radarAutoplay)&&(identical(other.widgetPlaceId, widgetPlaceId) || other.widgetPlaceId == widgetPlaceId)&&(identical(other.widgetBackgroundColor, widgetBackgroundColor) || other.widgetBackgroundColor == widgetBackgroundColor)&&(identical(other.widgetTextColor, widgetTextColor) || other.widgetTextColor == widgetTextColor)&&(identical(other.widgetBackgroundColorLight, widgetBackgroundColorLight) || other.widgetBackgroundColorLight == widgetBackgroundColorLight)&&(identical(other.widgetBackgroundColorDark, widgetBackgroundColorDark) || other.widgetBackgroundColorDark == widgetBackgroundColorDark)&&(identical(other.widgetTextColorLight, widgetTextColorLight) || other.widgetTextColorLight == widgetTextColorLight)&&(identical(other.widgetTextColorDark, widgetTextColorDark) || other.widgetTextColorDark == widgetTextColorDark)&&(identical(other.widgetBackgroundOpacity, widgetBackgroundOpacity) || other.widgetBackgroundOpacity == widgetBackgroundOpacity)&&(identical(other.widgetPadding, widgetPadding) || other.widgetPadding == widgetPadding)&&(identical(other.widgetFont, widgetFont) || other.widgetFont == widgetFont)&&(identical(other.measurements, measurements) || other.measurements == measurements)&&(identical(other.degrees, degrees) || other.degrees == degrees)&&(identical(other.wind, wind) || other.wind == wind)&&(identical(other.pressure, pressure) || other.pressure == pressure)&&(identical(other.timeformat, timeformat) || other.timeformat == timeformat)&&(identical(other.appFont, appFont) || other.appFont == appFont)&&(identical(other.weatherIconTheme, weatherIconTheme) || other.weatherIconTheme == weatherIconTheme)&&(identical(other.aqiStandard, aqiStandard) || other.aqiStandard == aqiStandard)&&(identical(other.language, language) || other.language == language)&&(identical(other.timeRange, timeRange) || other.timeRange == timeRange)&&(identical(other.timeStart, timeStart) || other.timeStart == timeStart)&&(identical(other.timeEnd, timeEnd) || other.timeEnd == timeEnd)&&(identical(other.weatherCacheVersion, weatherCacheVersion) || other.weatherCacheVersion == weatherCacheVersion)&&(identical(other.notificationChannelVersion, notificationChannelVersion) || other.notificationChannelVersion == notificationChannelVersion)&&(identical(other.clockSkewSeconds, clockSkewSeconds) || other.clockSkewSeconds == clockSkewSeconds));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,onboard,theme,location,notifications,notificationSound,notificationWeekdaysMask,persistentNotification,materialColor,colorPalette,amoledTheme,roundDegree,largeElement,hideMap,hideWeatherCharts,radarEnabled,radarColorSchemeId,radarSmooth,radarSnow,radarArrows,radarCells,radarLightning,radarAlerts,radarSatellite,radarCoverage,radarAutoplay,widgetPlaceId,widgetBackgroundColor,widgetTextColor,widgetBackgroundColorLight,widgetBackgroundColorDark,widgetTextColorLight,widgetTextColorDark,widgetBackgroundOpacity,widgetPadding,widgetFont,measurements,degrees,wind,pressure,timeformat,appFont,weatherIconTheme,aqiStandard,language,timeRange,timeStart,timeEnd,weatherCacheVersion,notificationChannelVersion,clockSkewSeconds]);
}

@override
String toString() {
    return 'AppSettings(onboard: $onboard, theme: $theme, location: $location, notifications: $notifications, notificationSound: $notificationSound, notificationWeekdaysMask: $notificationWeekdaysMask, persistentNotification: $persistentNotification, materialColor: $materialColor, colorPalette: $colorPalette, amoledTheme: $amoledTheme, roundDegree: $roundDegree, largeElement: $largeElement, hideMap: $hideMap, hideWeatherCharts: $hideWeatherCharts, radarEnabled: $radarEnabled, radarColorSchemeId: $radarColorSchemeId, radarSmooth: $radarSmooth, radarSnow: $radarSnow, radarArrows: $radarArrows, radarCells: $radarCells, radarLightning: $radarLightning, radarAlerts: $radarAlerts, radarSatellite: $radarSatellite, radarCoverage: $radarCoverage, radarAutoplay: $radarAutoplay, widgetPlaceId: $widgetPlaceId, widgetBackgroundColor: $widgetBackgroundColor, widgetTextColor: $widgetTextColor, widgetBackgroundColorLight: $widgetBackgroundColorLight, widgetBackgroundColorDark: $widgetBackgroundColorDark, widgetTextColorLight: $widgetTextColorLight, widgetTextColorDark: $widgetTextColorDark, widgetBackgroundOpacity: $widgetBackgroundOpacity, widgetPadding: $widgetPadding, widgetFont: $widgetFont, measurements: $measurements, degrees: $degrees, wind: $wind, pressure: $pressure, timeformat: $timeformat, appFont: $appFont, weatherIconTheme: $weatherIconTheme, aqiStandard: $aqiStandard, language: $language, timeRange: $timeRange, timeStart: $timeStart, timeEnd: $timeEnd, weatherCacheVersion: $weatherCacheVersion, notificationChannelVersion: $notificationChannelVersion, clockSkewSeconds: $clockSkewSeconds)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool onboard, String? theme, bool location, bool notifications, bool notificationSound, int? notificationWeekdaysMask, bool persistentNotification, bool materialColor, String colorPalette, bool amoledTheme, bool roundDegree, bool largeElement, bool hideMap, bool hideWeatherCharts, bool radarEnabled, int radarColorSchemeId, bool radarSmooth, bool radarSnow, bool radarArrows, bool radarCells, bool radarLightning, bool radarAlerts, bool radarSatellite, bool radarCoverage, bool radarAutoplay, int? widgetPlaceId, String? widgetBackgroundColor, String? widgetTextColor, String? widgetBackgroundColorLight, String? widgetBackgroundColorDark, String? widgetTextColorLight, String? widgetTextColorDark, int widgetBackgroundOpacity, int widgetPadding, String widgetFont, String measurements, String degrees, String wind, String pressure, String timeformat, String appFont, String weatherIconTheme, String aqiStandard, String? language, int? timeRange, String? timeStart, String? timeEnd, int weatherCacheVersion, int notificationChannelVersion, int clockSkewSeconds
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? onboard = null,Object? theme = freezed,Object? location = null,Object? notifications = null,Object? notificationSound = null,Object? notificationWeekdaysMask = freezed,Object? persistentNotification = null,Object? materialColor = null,Object? colorPalette = null,Object? amoledTheme = null,Object? roundDegree = null,Object? largeElement = null,Object? hideMap = null,Object? hideWeatherCharts = null,Object? radarEnabled = null,Object? radarColorSchemeId = null,Object? radarSmooth = null,Object? radarSnow = null,Object? radarArrows = null,Object? radarCells = null,Object? radarLightning = null,Object? radarAlerts = null,Object? radarSatellite = null,Object? radarCoverage = null,Object? radarAutoplay = null,Object? widgetPlaceId = freezed,Object? widgetBackgroundColor = freezed,Object? widgetTextColor = freezed,Object? widgetBackgroundColorLight = freezed,Object? widgetBackgroundColorDark = freezed,Object? widgetTextColorLight = freezed,Object? widgetTextColorDark = freezed,Object? widgetBackgroundOpacity = null,Object? widgetPadding = null,Object? widgetFont = null,Object? measurements = null,Object? degrees = null,Object? wind = null,Object? pressure = null,Object? timeformat = null,Object? appFont = null,Object? weatherIconTheme = null,Object? aqiStandard = null,Object? language = freezed,Object? timeRange = freezed,Object? timeStart = freezed,Object? timeEnd = freezed,Object? weatherCacheVersion = null,Object? notificationChannelVersion = null,Object? clockSkewSeconds = null,}) {
  return _then(_AppSettings(
onboard: null == onboard ? _self.onboard : onboard // ignore: cast_nullable_to_non_nullable
as bool,theme: freezed == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String?,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as bool,notifications: null == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as bool,notificationSound: null == notificationSound ? _self.notificationSound : notificationSound // ignore: cast_nullable_to_non_nullable
as bool,notificationWeekdaysMask: freezed == notificationWeekdaysMask ? _self.notificationWeekdaysMask : notificationWeekdaysMask // ignore: cast_nullable_to_non_nullable
as int?,persistentNotification: null == persistentNotification ? _self.persistentNotification : persistentNotification // ignore: cast_nullable_to_non_nullable
as bool,materialColor: null == materialColor ? _self.materialColor : materialColor // ignore: cast_nullable_to_non_nullable
as bool,colorPalette: null == colorPalette ? _self.colorPalette : colorPalette // ignore: cast_nullable_to_non_nullable
as String,amoledTheme: null == amoledTheme ? _self.amoledTheme : amoledTheme // ignore: cast_nullable_to_non_nullable
as bool,roundDegree: null == roundDegree ? _self.roundDegree : roundDegree // ignore: cast_nullable_to_non_nullable
as bool,largeElement: null == largeElement ? _self.largeElement : largeElement // ignore: cast_nullable_to_non_nullable
as bool,hideMap: null == hideMap ? _self.hideMap : hideMap // ignore: cast_nullable_to_non_nullable
as bool,hideWeatherCharts: null == hideWeatherCharts ? _self.hideWeatherCharts : hideWeatherCharts // ignore: cast_nullable_to_non_nullable
as bool,radarEnabled: null == radarEnabled ? _self.radarEnabled : radarEnabled // ignore: cast_nullable_to_non_nullable
as bool,radarColorSchemeId: null == radarColorSchemeId ? _self.radarColorSchemeId : radarColorSchemeId // ignore: cast_nullable_to_non_nullable
as int,radarSmooth: null == radarSmooth ? _self.radarSmooth : radarSmooth // ignore: cast_nullable_to_non_nullable
as bool,radarSnow: null == radarSnow ? _self.radarSnow : radarSnow // ignore: cast_nullable_to_non_nullable
as bool,radarArrows: null == radarArrows ? _self.radarArrows : radarArrows // ignore: cast_nullable_to_non_nullable
as bool,radarCells: null == radarCells ? _self.radarCells : radarCells // ignore: cast_nullable_to_non_nullable
as bool,radarLightning: null == radarLightning ? _self.radarLightning : radarLightning // ignore: cast_nullable_to_non_nullable
as bool,radarAlerts: null == radarAlerts ? _self.radarAlerts : radarAlerts // ignore: cast_nullable_to_non_nullable
as bool,radarSatellite: null == radarSatellite ? _self.radarSatellite : radarSatellite // ignore: cast_nullable_to_non_nullable
as bool,radarCoverage: null == radarCoverage ? _self.radarCoverage : radarCoverage // ignore: cast_nullable_to_non_nullable
as bool,radarAutoplay: null == radarAutoplay ? _self.radarAutoplay : radarAutoplay // ignore: cast_nullable_to_non_nullable
as bool,widgetPlaceId: freezed == widgetPlaceId ? _self.widgetPlaceId : widgetPlaceId // ignore: cast_nullable_to_non_nullable
as int?,widgetBackgroundColor: freezed == widgetBackgroundColor ? _self.widgetBackgroundColor : widgetBackgroundColor // ignore: cast_nullable_to_non_nullable
as String?,widgetTextColor: freezed == widgetTextColor ? _self.widgetTextColor : widgetTextColor // ignore: cast_nullable_to_non_nullable
as String?,widgetBackgroundColorLight: freezed == widgetBackgroundColorLight ? _self.widgetBackgroundColorLight : widgetBackgroundColorLight // ignore: cast_nullable_to_non_nullable
as String?,widgetBackgroundColorDark: freezed == widgetBackgroundColorDark ? _self.widgetBackgroundColorDark : widgetBackgroundColorDark // ignore: cast_nullable_to_non_nullable
as String?,widgetTextColorLight: freezed == widgetTextColorLight ? _self.widgetTextColorLight : widgetTextColorLight // ignore: cast_nullable_to_non_nullable
as String?,widgetTextColorDark: freezed == widgetTextColorDark ? _self.widgetTextColorDark : widgetTextColorDark // ignore: cast_nullable_to_non_nullable
as String?,widgetBackgroundOpacity: null == widgetBackgroundOpacity ? _self.widgetBackgroundOpacity : widgetBackgroundOpacity // ignore: cast_nullable_to_non_nullable
as int,widgetPadding: null == widgetPadding ? _self.widgetPadding : widgetPadding // ignore: cast_nullable_to_non_nullable
as int,widgetFont: null == widgetFont ? _self.widgetFont : widgetFont // ignore: cast_nullable_to_non_nullable
as String,measurements: null == measurements ? _self.measurements : measurements // ignore: cast_nullable_to_non_nullable
as String,degrees: null == degrees ? _self.degrees : degrees // ignore: cast_nullable_to_non_nullable
as String,wind: null == wind ? _self.wind : wind // ignore: cast_nullable_to_non_nullable
as String,pressure: null == pressure ? _self.pressure : pressure // ignore: cast_nullable_to_non_nullable
as String,timeformat: null == timeformat ? _self.timeformat : timeformat // ignore: cast_nullable_to_non_nullable
as String,appFont: null == appFont ? _self.appFont : appFont // ignore: cast_nullable_to_non_nullable
as String,weatherIconTheme: null == weatherIconTheme ? _self.weatherIconTheme : weatherIconTheme // ignore: cast_nullable_to_non_nullable
as String,aqiStandard: null == aqiStandard ? _self.aqiStandard : aqiStandard // ignore: cast_nullable_to_non_nullable
as String,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,timeRange: freezed == timeRange ? _self.timeRange : timeRange // ignore: cast_nullable_to_non_nullable
as int?,timeStart: freezed == timeStart ? _self.timeStart : timeStart // ignore: cast_nullable_to_non_nullable
as String?,timeEnd: freezed == timeEnd ? _self.timeEnd : timeEnd // ignore: cast_nullable_to_non_nullable
as String?,weatherCacheVersion: null == weatherCacheVersion ? _self.weatherCacheVersion : weatherCacheVersion // ignore: cast_nullable_to_non_nullable
as int,notificationChannelVersion: null == notificationChannelVersion ? _self.notificationChannelVersion : notificationChannelVersion // ignore: cast_nullable_to_non_nullable
as int,clockSkewSeconds: null == clockSkewSeconds ? _self.clockSkewSeconds : clockSkewSeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
