import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/settings/app_settings_state.dart';
import 'package:rain/core/settings/settings_notifier.dart';

/// Derived UI snapshot of theme/locale/widget/notification window fields.
///
/// Writes go through [settingsProvider] (`SettingsNotifier`).
final appSettingsProvider = Provider<AppSettingsState>(
  (ref) => AppSettingsState.fromAppSettings(ref.watch(settingsProvider)),
);

/// Watches the active UI locale from [appSettingsProvider].
final localeProvider = Provider<Locale>(
  (ref) => ref.watch(appSettingsProvider).locale,
);
