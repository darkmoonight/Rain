import 'package:material_ui/material_ui.dart';
import 'package:rain/core/utils/responsive_utils.dart';

class ThemeText {
  ThemeText._();

  static TextStyle? muted(
    ThemeData theme,
    TextStyle? base, {
    double height = 1.25,
  }) =>
      base?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: height);

  static TextStyle? appBarTitle(ThemeData theme) => theme.textTheme.titleMedium
      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 18);

  static TextStyle? settingsBody(
    BuildContext context, {
    double size = 15,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) => Theme.of(context).textTheme.bodyLarge?.copyWith(
    fontWeight: weight,
    color: color,
    fontSize: ResponsiveUtils.getResponsiveFontSize(context, size),
  );

  static TextStyle? settingsLabel(
    BuildContext context, {
    double size = 13,
    Color? color,
  }) => Theme.of(context).textTheme.bodyMedium?.copyWith(
    fontWeight: FontWeight.w500,
    color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
    fontSize: ResponsiveUtils.getResponsiveFontSize(context, size),
  );

  static TextStyle? stateTitle(ThemeData theme) => theme.textTheme.titleMedium
      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 18);
}
