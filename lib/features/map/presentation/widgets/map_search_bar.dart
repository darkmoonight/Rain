import 'package:material_ui/material_ui.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:latlong2/latlong.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/widgets/city_search_field.dart';
import 'package:rain/i18n/tr.dart';

/// Overlay search field for the map tab.
class MapSearchBar extends StatelessWidget {
  const MapSearchBar({
    super.key,
    required this.lat,
    required this.lon,
    required this.controller,
    required this.focusNode,
    required this.mapController,
    required this.constrain,
  });

  final double lat;
  final double lon;
  final TextEditingController controller;
  final FocusNode focusNode;
  final AnimatedMapController mapController;
  final Widget Function(Widget child, {required Alignment alignment}) constrain;

  @override
  Widget build(BuildContext context) {
    final inset = ResponsiveUtils.getResponsivePadding(context);

    return Positioned(
      top: inset,
      left: inset,
      right: inset,
      child: constrain(
        Material(
          elevation: AppConstants.elevationMedium,
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 52,
            child: CitySearchField(
              controller: controller,
              focusNode: focusNode,
              elevation: 0,
              icon: const Icon(IconsaxPlusLinear.global_search),
              margin: EdgeInsets.zero,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              optionsStyle: CitySearchOptionsStyle.paddedCard,
              optionsPadding: const EdgeInsets.symmetric(
                horizontal: AppConstants.cardPaddingHorizontal,
                vertical: AppConstants.cardPaddingVertical,
              ),
              iconButton: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  if (value.text.isNotEmpty) {
                    return IconButton(
                      onPressed: controller.clear,
                      icon: Icon(
                        IconsaxPlusLinear.close_circle,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                    );
                  }
                  return IconButton(
                    tooltip: 'location'.tr,
                    onPressed: () => mapController.animateTo(
                      dest: LatLng(lat, lon),
                      zoom: AppConstants.mapDefaultZoom,
                      rotation: 0,
                      duration: AppConstants.longAnimation,
                      curve: Curves.easeInOut,
                    ),
                    icon: const Icon(IconsaxPlusLinear.location),
                  );
                },
              ),
              onSelected: (selection) {
                if (!selection.hasCoordinates) return;
                mapController.mapController.move(
                  LatLng(selection.latitude!, selection.longitude!),
                  AppConstants.mapSearchZoom,
                );
                controller.clear();
                focusNode.unfocus();
              },
            ),
          ),
        ),
        alignment: Alignment.topCenter,
      ),
    );
  }
}
