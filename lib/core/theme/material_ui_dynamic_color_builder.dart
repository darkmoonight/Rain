import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Builds `material_ui` schemes from a seed so Flutter material schemes are not converted on the theme hot path.
class MaterialUiDynamicColorBuilder extends StatefulWidget {
  const MaterialUiDynamicColorBuilder({super.key, required this.builder});

  final Widget Function(ColorScheme? lightDynamic, ColorScheme? darkDynamic)
  builder;

  @override
  State<MaterialUiDynamicColorBuilder> createState() =>
      _MaterialUiDynamicColorBuilderState();
}

class _MaterialUiDynamicColorBuilderState
    extends State<MaterialUiDynamicColorBuilder> {
  ColorScheme? _light;
  ColorScheme? _dark;

  @override
  void initState() {
    super.initState();
    _loadDynamicSchemes();
  }

  Future<void> _loadDynamicSchemes() async {
    try {
      final corePalette = await DynamicColorPlugin.getCorePalette();
      if (!mounted) return;
      if (corePalette != null) {
        final seed = Color(corePalette.primary.get(40));
        if (kDebugMode) {
          debugPrint('dynamic_color: Core palette seed applied.');
        }
        setState(() {
          _light = ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.light,
          );
          _dark = ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.dark,
          );
        });
        return;
      }
    } on PlatformException {
      if (kDebugMode) {
        debugPrint('dynamic_color: Failed to obtain core palette.');
      }
    }

    try {
      final Color? accentColor = await DynamicColorPlugin.getAccentColor();
      if (!mounted) return;
      if (accentColor != null) {
        if (kDebugMode) {
          debugPrint('dynamic_color: Accent color seed applied.');
        }
        setState(() {
          _light = ColorScheme.fromSeed(
            seedColor: accentColor,
            brightness: Brightness.light,
          );
          _dark = ColorScheme.fromSeed(
            seedColor: accentColor,
            brightness: Brightness.dark,
          );
        });
        return;
      }
    } on PlatformException {
      if (kDebugMode) {
        debugPrint('dynamic_color: Failed to obtain accent color.');
      }
    }

    if (kDebugMode) {
      debugPrint('dynamic_color: Dynamic color not detected on this device.');
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(_light, _dark);
}
