import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/settings/settings_persistence.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/core/utils/fire_and_forget.dart';
import 'package:rain/domain/entities/app_settings.dart';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

String themePreferenceLabel(String? themeKey) => (themeKey ?? 'system').tr;

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => _fromSettings(ref.watch(settingsProvider));

  ThemeMode _fromSettings(AppSettings settings) {
    switch (settings.theme) {
      case 'system':
        return ThemeMode.system;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.light;
    }
  }

  Future<void> saveTheme(String themeMode) => setTheme(themeMode);

  Future<void> setTheme(String themeMode) async {
    await persistSettings(
      ref,
      (settings) => settings.copyWith(theme: themeMode),
    );
    state = _fromSettings(ref.read(settingsProvider));
    if (Platform.isAndroid) {
      fireAndForget(
        ref
            .read(widgetSettingsServiceProvider)
            .refreshWidgets(settings: ref.read(settingsProvider)),
        'ThemeModeNotifier.refreshWidgets',
      );
    }
  }

  Future<void> saveOledTheme(bool isOled) async {
    await persistSettings(
      ref,
      (settings) => settings.copyWith(amoledTheme: isOled),
    );
  }

  Future<void> saveMaterialTheme(bool isMaterial) async {
    await persistSettings(
      ref,
      (settings) => settings.copyWith(materialColor: isMaterial),
    );
  }
}
