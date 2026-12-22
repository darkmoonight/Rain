import 'package:flutter/widgets.dart';
import 'package:rain/core/config/settings_catalog.dart';
import 'package:rain/core/utils/image_cache_size.dart';

/// To add a theme: add PNGs under `assets/weather_icons/<id>/`, register the id, add `weatherIcon<Id>` to i18n, and list assets in pubspec.
class WeatherIconTheme {
  WeatherIconTheme._();

  static const String classic = 'classic';
  static const String defaultId = classic;
  static const String previewFile = 'sun.png';

  static const String _assetRoot = 'assets/weather_icons/';
  static const String _labelPrefix = 'weatherIcon';

  static const List<String> _catalog = [classic];

  static List<String> get choices => _catalog;

  static String resolve(String? id) =>
      SettingsCatalog.resolve(id, choices, defaultId);

  static String assetRoot(String? themeId) => '$_assetRoot${resolve(themeId)}/';

  static String asset(String fileName, {String? themeId}) =>
      '${assetRoot(themeId)}$fileName';

  static String label(String id) =>
      SettingsCatalog.label(id, choices, defaultId, _labelPrefix);

  static String previewAsset(String id) => asset(previewFile, themeId: id);

  static Widget previewLeading(String id, {double size = 32}) => Builder(
    builder: (context) => Image.asset(
      previewAsset(id),
      width: size,
      height: size,
      cacheWidth: imageCachePixels(context, size),
      cacheHeight: imageCachePixels(context, size),
    ),
  );
}
