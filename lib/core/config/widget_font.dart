import 'package:rain/core/config/settings_catalog.dart';

class WidgetFont {
  WidgetFont._();

  static const String system = 'system';
  static const String defaultId = system;

  static const List<String> choices = [
    system,
    'light',
    'medium',
    'condensed',
    'serif',
    'monospace',
  ];

  static String resolve(String? id) =>
      SettingsCatalog.resolve(id, choices, defaultId);

  static String label(String id) =>
      SettingsCatalog.label(id, choices, defaultId, 'widgetFont');
}
