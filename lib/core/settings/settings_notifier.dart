import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/core_providers.dart';
import 'package:rain/domain/entities/app_settings.dart';
import 'package:rain/i18n/locale_utils.dart';
import 'package:rain/i18n/strings.g.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// After apply or update, state is the persisted snapshot.
class SettingsNotifier extends Notifier<AppSettings> {
  Future<void> _applyChain = Future<void>.value();

  @override
  AppSettings build() => ref.watch(bootstrapProvider).settings;

  /// Updates in-memory state after a repository write outside apply.
  void replace(AppSettings settings) {
    if (!ref.mounted) return;
    state = settings;
  }

  /// Writes are serialized.
  Future<void> apply(AppSettings Function(AppSettings settings) update) {
    final run = _applyChain.then((_) => _applyNow(update));
    _applyChain = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<void> _applyNow(
    AppSettings Function(AppSettings settings) update,
  ) async {
    final updated = update(state);
    await ref.read(settingsRepositoryProvider).save(updated);
    if (!ref.mounted) return;
    state = updated;
  }

  /// Syncs slang locale when [locale] is set.
  Future<void> update({
    bool? amoledTheme,
    bool? materialColor,
    bool? roundDegree,
    bool? largeElement,
    Locale? locale,
    int? timeRange,
    String? timeStart,
    String? timeEnd,
    String? widgetBackgroundColorLight,
    String? widgetBackgroundColorDark,
    String? widgetTextColorLight,
    String? widgetTextColorDark,
  }) async {
    await apply(
      (settings) => settings.copyWith(
        amoledTheme: amoledTheme ?? settings.amoledTheme,
        materialColor: materialColor ?? settings.materialColor,
        roundDegree: roundDegree ?? settings.roundDegree,
        largeElement: largeElement ?? settings.largeElement,
        timeRange: timeRange ?? settings.timeRange,
        timeStart: timeStart ?? settings.timeStart,
        timeEnd: timeEnd ?? settings.timeEnd,
        widgetBackgroundColorLight:
            widgetBackgroundColorLight ?? settings.widgetBackgroundColorLight,
        widgetBackgroundColorDark:
            widgetBackgroundColorDark ?? settings.widgetBackgroundColorDark,
        widgetTextColorLight:
            widgetTextColorLight ?? settings.widgetTextColorLight,
        widgetTextColorDark:
            widgetTextColorDark ?? settings.widgetTextColorDark,
        language: locale == null
            ? settings.language
            : '${locale.languageCode}_${locale.countryCode}',
      ),
    );
    if (locale != null) {
      await LocaleSettings.setLocale(appLocaleFromFlutterLocale(locale));
    }
  }
}
