import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rain/core/config/settings_catalog.dart';
import 'package:rain/core/services/background_platform_service.dart';
import 'package:rain/core/utils/debug_log.dart';

typedef _GoogleTextThemeBuilder = TextTheme Function([TextTheme?]);

class _FontEntry {
  const _FontEntry.google(this.id, this._googleTextTheme) : _system = false;

  const _FontEntry.system(this.id) : _googleTextTheme = null, _system = true;

  final String id;
  final _GoogleTextThemeBuilder? _googleTextTheme;
  final bool _system;

  TextTheme apply(TextTheme base) {
    if (_system) {
      return base.apply(fontFamily: AppFont.platformFontFamily());
    }
    return _googleTextTheme!(base);
  }
}

/// To add a font: register an id in [_catalog], add `font<Id>` to every i18n file, then run slang.
class AppFont {
  AppFont._();

  static const String ubuntu = 'ubuntu';
  static const String system = 'system';
  static const String defaultId = ubuntu;
  static const String loadedSystemFamily = 'RainSystemFont';

  static const String _labelPrefix = 'font';

  static bool _systemFontLoaded = false;
  static Future<void>? _systemFontLoad;

  static final List<_FontEntry> _catalog = [
    const _FontEntry.google(ubuntu, GoogleFonts.ubuntuTextTheme),
    const _FontEntry.system(system),
    const _FontEntry.google(
      'barlowCondensed',
      GoogleFonts.barlowCondensedTextTheme,
    ),
    const _FontEntry.google('comfortaa', GoogleFonts.comfortaaTextTheme),
    const _FontEntry.google('dmSans', GoogleFonts.dmSansTextTheme),
    const _FontEntry.google('figtree', GoogleFonts.figtreeTextTheme),
    const _FontEntry.google('firaSans', GoogleFonts.firaSansTextTheme),
    const _FontEntry.google('ibmPlexSans', GoogleFonts.ibmPlexSansTextTheme),
    const _FontEntry.google('inter', GoogleFonts.interTextTheme),
    const _FontEntry.google('josefinSans', GoogleFonts.josefinSansTextTheme),
    const _FontEntry.google('kanit', GoogleFonts.kanitTextTheme),
    const _FontEntry.google('lato', GoogleFonts.latoTextTheme),
    const _FontEntry.google('lexend', GoogleFonts.lexendTextTheme),
    const _FontEntry.google('manrope', GoogleFonts.manropeTextTheme),
    const _FontEntry.google('montserrat', GoogleFonts.montserratTextTheme),
    const _FontEntry.google('notoSans', GoogleFonts.notoSansTextTheme),
    const _FontEntry.google('nunito', GoogleFonts.nunitoTextTheme),
    const _FontEntry.google('openSans', GoogleFonts.openSansTextTheme),
    const _FontEntry.google('oswald', GoogleFonts.oswaldTextTheme),
    const _FontEntry.google('outfit', GoogleFonts.outfitTextTheme),
    const _FontEntry.google(
      'playfairDisplay',
      GoogleFonts.playfairDisplayTextTheme,
    ),
    const _FontEntry.google('poppins', GoogleFonts.poppinsTextTheme),
    const _FontEntry.google('ptSans', GoogleFonts.ptSansTextTheme),
    const _FontEntry.google('quicksand', GoogleFonts.quicksandTextTheme),
    const _FontEntry.google('raleway', GoogleFonts.ralewayTextTheme),
    const _FontEntry.google('roboto', GoogleFonts.robotoTextTheme),
    const _FontEntry.google('rubik', GoogleFonts.rubikTextTheme),
    const _FontEntry.google('sourceSans3', GoogleFonts.sourceSans3TextTheme),
    const _FontEntry.google('spaceGrotesk', GoogleFonts.spaceGroteskTextTheme),
    const _FontEntry.google('workSans', GoogleFonts.workSansTextTheme),
  ];

  static final Map<String, _FontEntry> _byId = {
    for (final entry in _catalog) entry.id: entry,
  };

  static List<String> get choices => _catalog.map((entry) => entry.id).toList();

  static String resolve(String? id) =>
      SettingsCatalog.resolve(id, choices, defaultId);

  static String label(String id) =>
      SettingsCatalog.label(id, choices, defaultId, _labelPrefix);

  static TextTheme textTheme(String? id, TextTheme baseTheme) =>
      _byId[resolve(id)]!.apply(baseTheme);

  static Future<void> ensureSystemFontLoaded([String? fontId]) {
    if (fontId != null && resolve(fontId) != system) {
      return Future.value();
    }
    return _systemFontLoad ??= _loadSystemFont();
  }

  static Future<void> _loadSystemFont() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final raw = await fetchSystemFonts();
      if (raw == null || raw.isEmpty) {
        _systemFontLoad = null;
        return;
      }
      final loader = FontLoader(loadedSystemFamily);
      var added = 0;
      for (final item in raw) {
        if (item is! Map) continue;
        final rawBytes = item['bytes'];
        final bytes = switch (rawBytes) {
          Uint8List value => value,
          List<int> value => Uint8List.fromList(value),
          _ => null,
        };
        if (bytes == null || bytes.isEmpty) continue;
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
        added++;
      }
      if (added == 0) {
        _systemFontLoad = null;
        return;
      }
      await loader.load();
      _systemFontLoaded = true;
    } catch (e, st) {
      _systemFontLoad = null;
      debugLogError('AppFont.ensureSystemFontLoaded', e, st);
    }
  }

  /// Uses the engine-reported family when available, otherwise OS-specific generic families.
  @visibleForTesting
  static String platformFontFamily({String? engineFamily}) {
    if (_systemFontLoaded && engineFamily == null) return loadedSystemFamily;

    final resolved = engineFamily ?? _engineSystemFontFamily;
    if (resolved != null && resolved.isNotEmpty) return resolved;

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'sans-serif',
      TargetPlatform.iOS => '.AppleSystemUIFont',
      TargetPlatform.macOS => '.AppleSystemUIFont',
      TargetPlatform.windows => 'Segoe UI',
      TargetPlatform.linux => 'Roboto',
      _ => 'Roboto',
    };
  }

  static String? get _engineSystemFontFamily =>
      WidgetsBinding.instance.platformDispatcher.systemFontFamily;
}
