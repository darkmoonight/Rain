import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/settings/settings_notifier.dart';
import 'package:rain/domain/entities/app_settings.dart';

/// Applies [update] via [settingsProvider] and persists.
Future<void> persistSettings(
  Ref ref,
  AppSettings Function(AppSettings settings) update,
) => ref.read(settingsProvider.notifier).apply(update);

/// Widget-layer helper mirroring [persistSettings].
extension PersistSettingsOnWidgetRef on WidgetRef {
  Future<void> persistSettings(
    AppSettings Function(AppSettings settings) update,
  ) => read(settingsProvider.notifier).apply(update);
}
