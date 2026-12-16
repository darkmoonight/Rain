import 'dart:convert';

import 'package:home_widget/home_widget.dart';
import 'package:isar_community/isar.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/config/widget_registry.dart';
import 'package:rain/core/services/asset_cache_service.dart';
import 'package:rain/core/services/widget_background_service.dart';
import 'package:rain/core/weather/unit_converter.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/app_settings.dart';

/// Pushes current weather and styling into native home screen widgets.
class HomeWidgetService {
  HomeWidgetService(this._assets);

  final AssetCacheService _assets;

  /// Formats [temp] for widget display using user unit preferences.
  String _widgetTemperature(double temp, AppSettings settings) {
    final converted = UnitConverter.convertTemperature(temp, settings);
    if (converted == null) return '--°';
    return '$converted${UnitConverter.temperatureSuffix(settings)}';
  }

  /// Reads Isar and writes widget data for all registered widget providers.
  Future<bool> updateFromIsar(Isar isar, {AppSettings? settings}) async {
    try {
      final resolved =
          settings ??
          DomainMapper.settingsToDomain(
            await isar.settings.where().findFirst() ?? Settings(),
          );
      final bundle = await _buildWidgetBundle(isar, resolved);

      final dataResults = await Future.wait<bool?>([
        if (bundle != null)
          HomeWidget.saveWidgetData('widget_bundle', jsonEncode(bundle))
        else
          HomeWidget.saveWidgetData<String>('widget_bundle', null),
        HomeWidget.saveWidgetData('timeformat', resolved.timeformat),
        HomeWidget.saveWidgetData('widget_theme_mode', resolved.theme),
        ..._colorSaveTasks(resolved),
      ]);
      if (dataResults.contains(false)) return false;

      final updateResults = await Future.wait<bool?>(
        rainWidgetRegistry.map(
          (widget) => HomeWidget.updateWidget(
            androidName: widget.androidName,
            qualifiedAndroidName: widget.qualifiedAndroidName,
          ),
        ),
      );
      return !updateResults.contains(false);
    } catch (e, st) {
      debugLogError('HomeWidgetService.updateFromIsar', e, st);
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

  /// Builds the JSON payload for the current hour from main weather cache.
  Future<Map<String, dynamic>?> _buildWidgetBundle(
    Isar isar,
    AppSettings settings,
  ) async {
    final isarCache = await isar.mainWeatherCaches.where().findFirst();
    if (isarCache == null ||
        isarCache.time == null ||
        isarCache.time!.isEmpty ||
        isarCache.timezone == null ||
        isarCache.weathercode == null ||
        isarCache.temperature2M == null) {
      return null;
    }
    final cache = DomainMapper.forecastToDomain(isarCache);

    final clock = LocationClock.fromMainWeather(
      cache,
      settingsClockSkewSeconds: settings.clockSkewSeconds,
    );
    final indices = TimeIndexHelper.currentIndices(
      hourly: cache.time!,
      daily: cache.timeDaily ?? const [],
      clock: clock,
    );
    final hour = indices.hour.clamp(0, cache.weathercode!.length - 1);
    final day = cache.timeDaily == null || cache.timeDaily!.isEmpty
        ? 0
        : indices.day.clamp(0, cache.timeDaily!.length - 1);

    final location = await isar.locationCaches.where().findFirst();
    final locationName = location?.displayLabel ?? '';

    final sunrise = cache.sunrise != null && day < cache.sunrise!.length
        ? cache.sunrise![day]
        : null;
    final sunset = cache.sunset != null && day < cache.sunset!.length
        ? cache.sunset![day]
        : null;

    final statusWeather = StatusWeather.forTheme(settings.weatherIconTheme);

    final currentIcon = await _assets.getLocalImagePath(
      statusWeather.getImageNotification(
        cache.weathercode![hour],
        TimeIndexHelper.wallClockTimeString(clock),
        sunrise ?? '06:00',
        sunset ?? '18:00',
      ),
      assetRoot: statusWeather.assetRoot,
    );

    final temp = cache.temperature2M?[hour];

    return {
      'current': {
        'location': locationName,
        'temperature': temp == null
            ? '--°'
            : _widgetTemperature(temp, settings),
        'icon': currentIcon,
        'condition': statusWeather.getText(cache.weathercode![hour]),
      },
    };
  }

  /// Background entry point: refreshes stale cache and updates widgets from disk.
  static Future<bool> updateFromDisk() => runWidgetBackgroundRefresh(
    (isar) => HomeWidgetService(AssetCacheService()).updateFromIsar(isar),
  );
}
