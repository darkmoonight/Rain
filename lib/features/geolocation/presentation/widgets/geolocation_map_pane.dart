import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:latlong2/latlong.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/widgets/map_tiles.dart';

class GeolocationMapPane extends ConsumerWidget {
  const GeolocationMapPane({
    super.key,
    required this.mapController,
    required this.selectedPoint,
    required this.onLongPress,
  });

  final MapController mapController;
  final LatLng? selectedPoint;
  final void Function(double latitude, double longitude) onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final point = selectedPoint;
    final mapCache = ref.watch(mapTileCachesProvider).asData?.value.map;
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        backgroundColor: Theme.of(context).colorScheme.surface,
        initialCenter: const LatLng(
          AppConstants.mapInitialCenterLat,
          AppConstants.mapInitialCenterLon,
        ),
        initialZoom: AppConstants.mapInitialZoom,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        cameraConstraint: CameraConstraint.contain(
          bounds: LatLngBounds(const LatLng(-90, -180), const LatLng(90, 180)),
        ),
        onLongPress: (tapPosition, point) =>
            onLongPress(point.latitude, point.longitude),
      ),
      children: [
        buildRainMapDarkModeFilter(
          isDark: isDark,
          child: buildRainMapTileLayer(cacheStore: mapCache),
        ),
        if (point != null)
          MarkerLayer(
            markers: [
              Marker(
                point: point,
                width: 40,
                height: 40,
                child: Icon(
                  IconsaxPlusBold.location,
                  color: Theme.of(context).colorScheme.primary,
                  size: 36,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
