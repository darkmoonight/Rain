import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/data/mappers/settings_mapper.dart';
import 'package:rain/data/models/db.dart';

/// Fills widget appearance fields missing on older settings rows.
Future<bool> migrateWidgetAppearanceIfNeeded(
  Isar isar,
  Settings settings,
) async {
  final opacity = normalizeWidgetBackgroundOpacity(
    settings.widgetBackgroundOpacity,
  );
  final padding = normalizeWidgetPadding(settings.widgetPadding);
  final font = normalizeWidgetFont(settings.widgetFont);
  if (opacity == settings.widgetBackgroundOpacity &&
      padding == settings.widgetPadding &&
      font == settings.widgetFont) {
    return false;
  }

  settings.widgetBackgroundOpacity = opacity;
  settings.widgetPadding = padding;
  settings.widgetFont = font;
  await isar.writeTxn(() => isar.settings.put(settings));
  return true;
}

/// Restores the previous widget padding for existing installs.
Future<bool> resetLegacyWidgetPaddingIfNeeded(
  Isar isar,
  Settings settings,
  String directory,
) async {
  try {
    final marker = File('$directory/widget_padding_layout_default');
    if (await marker.exists()) return false;

    var changed = false;
    if (settings.widgetPadding == 12) {
      settings.widgetPadding = 0;
      await isar.writeTxn(() => isar.settings.put(settings));
      changed = true;
    }
    await marker.writeAsString('0');
    return changed;
  } catch (e, st) {
    debugLogError('resetLegacyWidgetPaddingIfNeeded', e, st);
    return false;
  }
}
