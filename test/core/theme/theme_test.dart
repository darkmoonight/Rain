import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/theme/theme.dart';

void main() {
  group('theme tokens', () {
    test('color schemes use expected brightness', () {
      expect(colorSchemeLight.brightness, Brightness.light);
      expect(colorSchemeDark.brightness, Brightness.dark);
    });

    test('palette constants are defined', () {
      expect(oledColor, Colors.black);
    });

    test('base themes enable Material 3', () {
      expect(baseLight.useMaterial3, isTrue);
      expect(baseDark.useMaterial3, isTrue);
    });
  });
}
