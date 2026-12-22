import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/settings/settings_persistence.dart';
import 'package:rain/data/mappers/settings_mapper.dart';
import 'package:rain/domain/entities/app_settings.dart';

class WidgetSettingsService {
  WidgetSettingsService(this._ref);

  final Ref _ref;

  Future<bool> refreshWidgets({AppSettings? settings}) {
    final AppSettings resolved = settings ?? _ref.read(settingsProvider);
    return _ref.read(homeWidgetServiceProvider).update(resolved, null);
  }

  Future<bool> _saveAndRefresh(
    AppSettings Function(AppSettings settings) update,
  ) async {
    await persistSettings(_ref, update);
    return refreshWidgets(settings: _ref.read(settingsProvider));
  }

  Future<bool> updateBackgroundColor({
    required bool lightTheme,
    required String color,
  }) => _saveAndRefresh(
    (settings) => lightTheme
        ? settings.copyWith(widgetBackgroundColorLight: color)
        : settings.copyWith(widgetBackgroundColorDark: color),
  );

  Future<bool> updateTextColor({
    required bool lightTheme,
    required String color,
  }) => _saveAndRefresh(
    (settings) => lightTheme
        ? settings.copyWith(widgetTextColorLight: color)
        : settings.copyWith(widgetTextColorDark: color),
  );

  /// Null color restores the Material You default.
  Future<bool> resetBackgroundColor({required bool lightTheme}) =>
      _saveAndRefresh(
        (settings) => lightTheme
            ? settings.copyWith(widgetBackgroundColorLight: null)
            : settings.copyWith(widgetBackgroundColorDark: null),
      );

  /// Null color restores the Material You default.
  Future<bool> resetTextColor({required bool lightTheme}) => _saveAndRefresh(
    (settings) => lightTheme
        ? settings.copyWith(widgetTextColorLight: null)
        : settings.copyWith(widgetTextColorDark: null),
  );

  Future<bool> resetAllWidgetColors() => _saveAndRefresh(
    (settings) => settings.copyWith(
      widgetBackgroundColorLight: null,
      widgetBackgroundColorDark: null,
      widgetTextColorLight: null,
      widgetTextColorDark: null,
      widgetBackgroundColor: null,
      widgetTextColor: null,
    ),
  );

  /// A null id selects the main location.
  Future<bool> updateWidgetPlaceId(int? placeId) =>
      _saveAndRefresh((settings) => settings.copyWith(widgetPlaceId: placeId));

  Future<bool> updateBackgroundOpacity(int opacity) => _saveAndRefresh(
    (settings) => settings.copyWith(
      widgetBackgroundOpacity: normalizeWidgetBackgroundOpacity(opacity),
    ),
  );

  Future<bool> updatePadding(int padding) => _saveAndRefresh(
    (settings) =>
        settings.copyWith(widgetPadding: normalizeWidgetPadding(padding)),
  );

  Future<bool> updateFont(String font) => _saveAndRefresh(
    (settings) => settings.copyWith(widgetFont: normalizeWidgetFont(font)),
  );
}
