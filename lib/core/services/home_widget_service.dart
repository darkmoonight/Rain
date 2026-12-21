import 'dart:convert';

import 'package:home_widget/home_widget.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/config/widget_registry.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/services/asset_cache_service.dart';
import 'package:rain/core/services/widget_background_service.dart';
import 'package:rain/core/utils/location_label.dart';
import 'package:rain/core/weather/unit_converter.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/domain/entities/app_settings.dart';
import 'package:rain/domain/entities/saved_place.dart';
import 'package:rain/domain/repositories/cities_repository.dart';
import 'package:rain/domain/repositories/location_cache_repository.dart';
import 'package:rain/domain/repositories/weather_repository.dart';
import 'package:timezone/timezone.dart' as tz;

/// Pushes current weather and styling into native home screen widgets.
class HomeWidgetService {
  HomeWidgetService(
    this._assets, {
    this.weatherRepository,
    this.citiesRepository,
    this.locationCacheRepository,
  });

  final AssetCacheService _assets;
  final WeatherRepository? weatherRepository;
  final CitiesRepository? citiesRepository;
  final LocationCacheRepository? locationCacheRepository;

  static const _fallbackSunrise = '06:00';
  static const _fallbackSunset = '18:00';

  /// Formats [temp] for widget display using user unit preferences.
  String _widgetTemperature(double? temp, AppSettings settings) {
    if (temp == null) return '--°';
    final converted = UnitConverter.convertTemperature(temp, settings);
    if (converted == null) return '--°';
    return '$converted${UnitConverter.temperatureSuffix(settings)}';
  }

  /// Writes widget data for [settings] and the selected [place], or the main cache.
  Future<bool> update(AppSettings settings, SavedPlace? place) async {
    try {
      final bundle = await _buildWidgetBundle(settings, place);

      final dataResults = await Future.wait<bool?>([
        if (bundle != null)
          HomeWidget.saveWidgetData('widget_bundle', jsonEncode(bundle))
        else
          HomeWidget.saveWidgetData<String>('widget_bundle', null),
        HomeWidget.saveWidgetData('timeformat', settings.timeformat),
        HomeWidget.saveWidgetData('widget_theme_mode', settings.theme),
        HomeWidget.saveWidgetData(
          'widget_background_opacity',
          settings.widgetBackgroundOpacity,
        ),
        HomeWidget.saveWidgetData('widget_padding', settings.widgetPadding),
        HomeWidget.saveWidgetData('widget_font', settings.widgetFont),
        ..._colorSaveTasks(settings),
      ]);
      if (dataResults.contains(false)) return false;

      final updateResults = await Future.wait<bool?>(
        rainWidgetRegistry.map(
          (widget) =>
              HomeWidget.updateWidget(
                androidName: widget.androidName,
                qualifiedAndroidName: widget.qualifiedAndroidName,
              ).catchError((Object error, StackTrace stackTrace) {
                debugLogError(
                  'HomeWidgetService.updateWidget',
                  error,
                  stackTrace,
                );
                return false;
              }),
        ),
      );
      return !updateResults.contains(false);
    } catch (e, st) {
      debugLogError('HomeWidgetService.update', e, st);
      return false;
    }
  }

  List<Future<bool?>> _colorSaveTasks(AppSettings settings) => [
    _saveColorPref(
      'background_color_light',
      settings.widgetBackgroundColorLight,
    ),
    _saveColorPref('background_color_dark', settings.widgetBackgroundColorDark),
    _saveColorPref('text_color_light', settings.widgetTextColorLight),
    _saveColorPref('text_color_dark', settings.widgetTextColorDark),
  ];

  Future<bool?> _saveColorPref(String key, String? color) {
    if (color != null && color.isNotEmpty) {
      return HomeWidget.saveWidgetData(key, color);
    }
    return HomeWidget.saveWidgetData<String>(key, null);
  }

  /// Builds the JSON payload from the selected city or main weather cache.
  Future<Map<String, dynamic>?> _buildWidgetBundle(
    AppSettings settings,
    SavedPlace? place,
  ) async {
    final selected = place ?? await _selectedPlace(settings);
    if (selected != null) {
      final fromPlace = await _bundleFromPlace(selected, settings);
      if (fromPlace != null) return fromPlace;
    }
    return _bundleFromMain(settings);
  }

  Future<SavedPlace?> _selectedPlace(AppSettings settings) async {
    final placeId = settings.widgetPlaceId;
    final cities = citiesRepository;
    if (placeId == null || cities == null) return null;
    return cities.getById(placeId);
  }

  Future<Map<String, dynamic>?> _bundleFromMain(AppSettings settings) async {
    final weather = weatherRepository;
    final locations = locationCacheRepository;
    if (weather == null || locations == null) return null;
    final cached = await weather.readCache();
    final cache = cached.weather;
    if (cache == null) return null;
    final time = cache.time;
    final weathercode = cache.weathercode;
    final temperature2M = cache.temperature2M;
    if (time == null ||
        time.isEmpty ||
        cache.timezone == null ||
        weathercode == null ||
        temperature2M == null ||
        !cache.hasConsistentHourly) {
      return null;
    }
    final location = cached.location ?? await locations.read();
    final locationName = location.displayLabel;
    final clock = LocationClock.fromMainWeather(
      cache,
      settingsClockSkewSeconds: settings.clockSkewSeconds,
    );
    return _bundleFromFields(
      time: time,
      timeDaily: cache.timeDaily,
      weathercode: weathercode,
      temperature2M: temperature2M,
      sunrise: cache.sunrise,
      sunset: cache.sunset,
      locationName: locationName,
      clock: clock,
      settings: settings,
    );
  }

  Future<Map<String, dynamic>?> _bundleFromPlace(
    SavedPlace place,
    AppSettings settings,
  ) async {
    final time = place.time;
    final weathercode = place.weathercode;
    final temperature2M = place.temperature2M;
    if (time == null ||
        time.isEmpty ||
        weathercode == null ||
        temperature2M == null ||
        !place.hasConsistentHourly) {
      return null;
    }
    final clock = LocationClock.fromSavedPlace(
      place,
      settingsClockSkewSeconds: settings.clockSkewSeconds,
    );
    return _bundleFromFields(
      time: time,
      timeDaily: place.timeDaily,
      weathercode: weathercode,
      temperature2M: temperature2M,
      sunrise: place.sunrise,
      sunset: place.sunset,
      locationName: formatLocationLabel(place.city, place.district),
      clock: clock,
      settings: settings,
    );
  }

  Future<Map<String, dynamic>?> _bundleFromFields({
    required List<String> time,
    required List<DateTime>? timeDaily,
    required List<int> weathercode,
    required List<double> temperature2M,
    required List<String?>? sunrise,
    required List<String?>? sunset,
    required String locationName,
    required LocationClock clock,
    required AppSettings settings,
  }) async {
    final indices = TimeIndexHelper.currentIndices(
      hourly: time,
      daily: timeDaily ?? const [],
      clock: clock,
    );
    final hour = indices.hour.clamp(0, weathercode.length - 1);
    final day = timeDaily == null || timeDaily.isEmpty
        ? 0
        : indices.day.clamp(0, timeDaily.length - 1);

    final sun = _sunTimesForDay(day, sunrise, sunset);

    final statusWeather = StatusWeather.forTheme(settings.weatherIconTheme);

    final currentIcon = await _assets.getLocalImagePath(
      statusWeather.getImageNotification(
        weathercode[hour],
        TimeIndexHelper.wallClockTimeString(clock),
        sun.sunrise,
        sun.sunset,
      ),
      assetRoot: statusWeather.assetRoot,
    );

    final temp = hour < temperature2M.length ? temperature2M[hour] : null;
    final hourly = await _hourlySlots(
      time: time,
      timeDaily: timeDaily,
      weathercode: weathercode,
      temperature2M: temperature2M,
      sunrise: sunrise,
      sunset: sunset,
      startHour: hour,
      clock: clock,
      settings: settings,
      statusWeather: statusWeather,
    );

    return {
      'current': {
        'location': locationName,
        'temperature': _widgetTemperature(temp, settings),
        'icon': currentIcon,
        'condition': statusWeather.getText(weathercode[hour]),
      },
      'clockSkewSeconds': clock.clockSkewSeconds,
      'hourly': hourly,
    };
  }

  Future<List<Map<String, dynamic>>> _hourlySlots({
    required List<String> time,
    required List<DateTime>? timeDaily,
    required List<int> weathercode,
    required List<double> temperature2M,
    required List<String?>? sunrise,
    required List<String?>? sunset,
    required int startHour,
    required LocationClock clock,
    required AppSettings settings,
    required StatusWeather statusWeather,
  }) async {
    final slots = <Map<String, dynamic>>[];
    final end = (startHour + 24).clamp(0, time.length);
    final iconPaths = <String, String>{};
    for (var i = startHour; i < end && i < weathercode.length; i++) {
      final day = _dayIndexForHour(time[i], timeDaily);
      final sun = _sunTimesForDay(day, sunrise, sunset);
      final iconName = statusWeather.getImageNotification(
        weathercode[i],
        time[i],
        sun.sunrise,
        sun.sunset,
      );
      final iconPath = iconPaths[iconName] ??= await _assets.getLocalImagePath(
        iconName,
        assetRoot: statusWeather.assetRoot,
      );
      final temp = i < temperature2M.length ? temperature2M[i] : null;
      slots.add({
        'timeMs': _hourEpochMs(time[i], clock),
        'temperature': _widgetTemperature(temp, settings),
        'icon': iconPath,
        'condition': statusWeather.getText(weathercode[i]),
      });
    }
    return slots;
  }

  ({String sunrise, String sunset}) _sunTimesForDay(
    int day,
    List<String?>? sunrise,
    List<String?>? sunset,
  ) {
    final sunriseAt = sunrise != null && day < sunrise.length
        ? sunrise[day]
        : null;
    final sunsetAt = sunset != null && day < sunset.length ? sunset[day] : null;
    return (
      sunrise: sunriseAt ?? _fallbackSunrise,
      sunset: sunsetAt ?? _fallbackSunset,
    );
  }

  int _dayIndexForHour(String iso, List<DateTime>? timeDaily) {
    if (timeDaily == null || timeDaily.isEmpty) return 0;
    final index = TimeIndexHelper.indexOfCalendarDay(
      timeDaily,
      TimeIndexHelper.parseForecastDate(iso),
    );
    return index < 0 ? 0 : index;
  }

  /// Converts a local hourly timestamp to epoch milliseconds.
  int _hourEpochMs(String iso, LocationClock clock) {
    final local = TimeIndexHelper.parseForecastDateTime(iso);
    final zone = clock.timezone;
    if (zone != null && zone.isNotEmpty) {
      try {
        return tz.TZDateTime(
          tz.getLocation(zone),
          local.year,
          local.month,
          local.day,
          local.hour,
          local.minute,
        ).millisecondsSinceEpoch;
      } catch (e, st) {
        debugLogError('HomeWidgetService._hourEpochMs', e, st);
      }
    }
    final offset = clock.utcOffsetSeconds;
    if (offset != null) {
      return DateTime.utc(
            local.year,
            local.month,
            local.day,
            local.hour,
            local.minute,
          ).millisecondsSinceEpoch -
          offset * 1000;
    }
    return DateTime(
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
    ).millisecondsSinceEpoch;
  }

  /// Background entry point: refreshes stale cache and updates widgets from disk.
  ///
  /// Pass [fetchIfStale] false on foreground launch so widgets update from the
  /// current cache while UI notifiers and Workmanager own the network refresh.
  static Future<bool> updateFromDisk({bool fetchIfStale = true}) =>
      runWidgetBackgroundRefresh((container) async {
        final settings = await container
            .read(settingsRepositoryProvider)
            .getSettings();
        return container.read(homeWidgetServiceProvider).update(settings, null);
      }, fetchIfStale: fetchIfStale);
}
