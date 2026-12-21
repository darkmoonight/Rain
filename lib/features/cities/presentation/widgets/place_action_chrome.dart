import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/i18n/tr.dart';

/// Mobile drag handle at the top of the place action sheet.
class PlaceActionDragHandle extends StatelessWidget {
  const PlaceActionDragHandle({
    super.key,
    required this.colorScheme,
    required this.isMobile,
  });

  final ColorScheme colorScheme;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    if (!isMobile) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(
        top: AppConstants.spacingM,
        bottom: AppConstants.spacingS,
      ),
      width: 32,
      height: 4,
      decoration: BoxDecoration(
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
        borderRadius: const BorderRadius.all(Radius.circular(2)),
      ),
    );
  }
}

/// Header with icon, title, and save button for [PlaceAction].
class PlaceActionHeader extends StatelessWidget {
  const PlaceActionHeader({
    super.key,
    required this.colorScheme,
    required this.padding,
    required this.edit,
    required this.saveButton,
  });

  final ColorScheme colorScheme;
  final double padding;
  final bool edit;
  final Widget saveButton;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: padding * 1.5,
        vertical: padding,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingS + 2),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(
                AppConstants.borderRadiusMedium,
              ),
            ),
            child: Icon(
              edit ? IconsaxPlusBold.edit : IconsaxPlusBold.location_add,
              size: AppConstants.iconSizeLarge,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          SizedBox(width: padding * 1.2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  edit ? 'edit'.tr : 'create'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXS),
                Text(
                  edit ? 'editCityHint'.tr : 'createCityHint'.tr,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          SizedBox(width: padding * 0.8),
          saveButton,
        ],
      ),
    );
  }
}

/// Save/done button for the place action sheet.
class PlaceActionSaveButton extends StatelessWidget {
  const PlaceActionSaveButton({
    super.key,
    required this.colorScheme,
    required this.canCompose,
    required this.isSaving,
    required this.edit,
    required this.onPressed,
  });

  final ColorScheme colorScheme;
  final bool canCompose;
  final bool isSaving;
  final bool edit;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: canCompose || isSaving ? 1.0 : 0.92,
      duration: AppConstants.longAnimation,
      curve: Curves.easeOutCubic,
      child: Material(
        color: canCompose || isSaving
            ? colorScheme.primary
            : colorScheme.surfaceContainerHigh,
        elevation: canCompose || isSaving ? AppConstants.elevationLow : 0,
        shadowColor: colorScheme.primary.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
        child: InkWell(
          onTap: (canCompose && !isSaving) ? onPressed : null,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: AppConstants.spacingS,
            ),
            child: isSaving
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.onPrimary,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        IconsaxPlusBold.tick_circle,
                        size: AppConstants.iconSizeSmall,
                        color: canCompose
                            ? colorScheme.onPrimary
                            : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppConstants.spacingXS + 2),
                      Text(
                        edit ? 'save'.tr : 'done'.tr,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          color: canCompose
                              ? colorScheme.onPrimary
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
