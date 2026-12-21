import 'package:rain/core/config/settings_catalog.dart';

/// Widget typeface choices.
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

  /// Resolves a stored widget font id.
  static String resolve(String? id) =>
      SettingsCatalog.resolve(id, choices, defaultId);

  /// Localized widget font label.
  static String label(String id) =>
      SettingsCatalog.label(id, choices, defaultId, 'widgetFont');
}
