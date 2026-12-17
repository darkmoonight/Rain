import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/widgets/button.dart';
import 'package:rain/core/widgets/place_form_fields.dart';
import 'package:rain/i18n/tr.dart';

/// Bottom confirm card: title, place fields, and Done.
class GeolocationConfirmSheet extends StatelessWidget {
  const GeolocationConfirmSheet({
    super.key,
    required this.maxHeight,
    required this.pad,
    required this.submitReserve,
    required this.isWideChrome,
    required this.isShortHeight,
    required this.editDetailsExpanded,
    required this.onEditDetailsExpandedChanged,
    required this.title,
    required this.subtitle,
    required this.latitudeController,
    required this.longitudeController,
    required this.cityController,
    required this.districtController,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final double maxHeight;
  final double pad;
  final double submitReserve;
  final bool isWideChrome;
  final bool isShortHeight;
  final bool editDetailsExpanded;
  final ValueChanged<bool> onEditDetailsExpandedChanged;
  final String title;
  final String subtitle;
  final TextEditingController latitudeController;
  final TextEditingController longitudeController;
  final TextEditingController cityController;
  final TextEditingController districtController;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final children = _sheetChildren(context, scheme);
    final done = Padding(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, 12),
      child: MyTextButton(
        text: 'done'.tr,
        isLoading: isSubmitting,
        onPressed: onSubmit,
      ),
    );

    final Widget body;
    if (isShortHeight) {
      final scrollMax = (maxHeight - submitReserve).clamp(0.0, maxHeight);
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRect(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: scrollMax),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: children,
              ),
            ),
          ),
          done,
        ],
      );
    } else {
      body = ListView(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        children: [...children, done],
      );
    }

    return Material(
      elevation: AppConstants.elevationMedium,
      color: scheme.surface,
      borderRadius: isWideChrome
          ? BorderRadius.circular(AppConstants.borderRadiusLarge)
          : const BorderRadius.vertical(
              top: Radius.circular(AppConstants.borderRadiusLarge),
            ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: body,
      ),
    );
  }

  List<Widget> _sheetChildren(BuildContext context, ColorScheme scheme) {
    final titleStyle = Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w600);
    final subtitleStyle = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: scheme.onSurfaceVariant);

    return [
      const Gap(6),
      Center(
        child: Container(
          width: 32,
          height: 4,
          decoration: BoxDecoration(
            color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(pad, 10, pad, 0),
        child: Center(
          child: Text(title, style: titleStyle, textAlign: TextAlign.center),
        ),
      ),
      if (subtitle.isNotEmpty)
        Padding(
          padding: EdgeInsets.fromLTRB(pad, 2, pad, 0),
          child: Center(
            child: Text(
              subtitle,
              style: subtitleStyle,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      _buildPlaceSection(context),
    ];
  }

  Widget _buildPlaceSection(BuildContext context) {
    final fields = PlaceFormFields(
      latitudeController: latitudeController,
      longitudeController: longitudeController,
      cityController: cityController,
      districtController: districtController,
      fieldMargin: const EdgeInsets.only(top: 4),
      fieldSpacing: 4,
      horizontalPadding: 0,
    );

    if (!isShortHeight) {
      return Padding(
        padding: EdgeInsets.fromLTRB(pad, 4, pad, 4),
        child: fields,
      );
    }

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: ValueKey(editDetailsExpanded),
        maintainState: true,
        initiallyExpanded: editDetailsExpanded,
        onExpansionChanged: (expanded) {
          if (expanded == editDetailsExpanded) return;
          onEditDetailsExpandedChanged(expanded);
        },
        tilePadding: EdgeInsets.symmetric(horizontal: pad),
        childrenPadding: EdgeInsets.fromLTRB(pad, 0, pad, 4),
        title: Text(
          'editDetails'.tr,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        children: [fields],
      ),
    );
  }
}
