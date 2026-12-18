import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/url_launcher_util.dart';
import 'package:rain/features/map/application/radar_overlay_notifier.dart';
import 'package:rain/i18n/tr.dart';

/// Bottom sheet for LibreWXR layer toggles and radar style options.
class RadarLayersSheet extends ConsumerWidget {
  const RadarLayersSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const RadarLayersSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radar = ref.watch(radarOverlayProvider);
    final notifier = ref.read(radarOverlayProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacingL,
          0,
          AppConstants.spacingL,
          AppConstants.spacingL,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('radarLayers'.tr, style: theme.textTheme.titleMedium),
              const Gap(AppConstants.spacingM),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('radarArrows'.tr),
                value: radar.showArrows,
                onChanged: notifier.setShowArrows,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('radarCells'.tr),
                value: radar.showCells,
                onChanged: notifier.setShowCells,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('radarLightning'.tr),
                value: radar.showLightning,
                onChanged: notifier.setShowLightning,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('radarAlerts'.tr),
                value: radar.showAlerts,
                onChanged: notifier.setShowAlerts,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('radarSatellite'.tr),
                value: radar.showSatellite,
                onChanged: (v) => notifier.setShowSatellite(v),
              ),
              const Gap(AppConstants.spacingS),
              Text('radarPalette'.tr, style: theme.textTheme.titleSmall),
              const Gap(AppConstants.spacingS),
              if (radar.colorSchemes.isEmpty)
                Text(
                  'Universal Blue',
                  style: theme.textTheme.bodyMedium,
                )
              else
                DropdownButtonFormField<int>(
                  initialValue: radar.colorSchemes.any(
                    (s) => s.id == radar.colorSchemeId,
                  )
                      ? radar.colorSchemeId
                      : radar.colorSchemes.first.id,
                  isExpanded: true,
                  items: [
                    for (final scheme in radar.colorSchemes)
                      DropdownMenuItem(
                        value: scheme.id,
                        child: Text(scheme.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (id) {
                    if (id != null) notifier.setColorSchemeId(id);
                  },
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('radarSmooth'.tr),
                value: radar.smooth,
                onChanged: notifier.setSmooth,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('radarSnow'.tr),
                value: radar.snow,
                onChanged: notifier.setSnow,
              ),
              const Gap(AppConstants.spacingM),
              Text(
                'radarAlertDisclaimer'.tr,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.3,
                ),
              ),
              const Gap(AppConstants.spacingS),
              Text(
                'radarDataSourcesNote'.tr,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.3,
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => openUrl(AppConstants.libreWxrDataSourcesUrl),
                  child: Text('radarDataSources'.tr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
