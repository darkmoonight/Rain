import 'package:material_ui/material_ui.dart';
import 'package:rain/core/constants/app_constants.dart';

abstract final class SettingsCardShape {
  /// Returns null on non-AMOLED so the theme default shape is used.
  static ShapeBorder? cardShape({
    required bool amoledTheme,
    required ColorScheme colorScheme,
  }) {
    if (!amoledTheme) return null;

    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
      side: BorderSide(
        color: settingsDividerColor(colorScheme),
        width: AppConstants.borderWidthThin,
      ),
    );
  }

  static Color settingsDividerColor(ColorScheme colorScheme) =>
      colorScheme.outlineVariant.withValues(alpha: 0.3);
}
