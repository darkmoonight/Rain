import 'package:material_ui/material_ui.dart';
import 'package:rain/core/constants/app_constants.dart';

class HourlyStripCard extends StatelessWidget {
  const HourlyStripCard({super.key, required this.child});

  final Widget child;

  /// Strip height follows text scale.
  static double heightFor(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    if (scale <= 1) return AppConstants.hourlyWidgetHeight;
    return AppConstants.hourlyWidgetHeight * scale;
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: AppConstants.cardBottomMargin),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.cardPaddingHorizontal,
        vertical: AppConstants.cardPaddingVertical,
      ),
      child: SizedBox(
        height: heightFor(context),
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) =>
              notification.metrics.axis == Axis.horizontal,
          child: child,
        ),
      ),
    ),
  );
}

class HourlyStripSeparator extends StatelessWidget {
  const HourlyStripSeparator({super.key});

  @override
  Widget build(BuildContext context) => const VerticalDivider(
    width: AppConstants.cardPaddingHorizontal,
    indent: AppConstants.hourlySeparatorIndent,
    endIndent: AppConstants.hourlySeparatorIndent,
  );
}

class HourlyStripTile extends StatelessWidget {
  const HourlyStripTile({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.symmetric(
        vertical: AppConstants.hourlyItemMarginVertical,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.hourlyItemPaddingHorizontal,
        vertical: AppConstants.hourlyItemPaddingVertical,
      ),
      decoration: BoxDecoration(
        color: selected
            ? Theme.of(context).colorScheme.secondaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
      ),
      child: child,
    ),
  );
}
