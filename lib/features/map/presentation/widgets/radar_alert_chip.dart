import 'package:material_ui/material_ui.dart';
import 'package:rain/core/constants/app_constants.dart';

/// Compact severity, status, or hazard chip on the radar alert sheet.
class RadarAlertChip extends StatelessWidget {
  const RadarAlertChip({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.pill = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.spacingM,
        vertical: pill ? AppConstants.spacingXS + 2 : AppConstants.spacingXS,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(
          pill ? 999 : AppConstants.borderRadiusSmall,
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
