import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/settings/app_settings_state.dart';
import 'package:rain/core/settings/settings_notifier.dart';

/// Writes go through settingsProvider.
final appSettingsProvider = Provider<AppSettingsState>(
  (ref) => AppSettingsState.fromAppSettings(ref.watch(settingsProvider)),
);

final localeProvider = Provider<Locale>(
  (ref) => ref.watch(appSettingsProvider).locale,
);
