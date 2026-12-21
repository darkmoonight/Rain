import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/fire_and_forget.dart';
import 'package:rain/core/utils/url_launcher_util.dart';
import 'package:rain/features/map/application/radar_overlay_notifier.dart';
import 'package:rain/i18n/tr.dart';

/// LibreWXR layers and style bottom sheet.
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
    final radar = ref.watch(
      radarOverlayProvider.select(
        (s) => (
          enabled: s.enabled,
          stackIdle: s.stackIdle,
          showArrows: s.showArrows,
          showCells: s.showCells,
          showLightning: s.showLightning,
          showAlerts: s.showAlerts,
          showSatellite: s.showSatellite,
          showCoverage: s.showCoverage,
          colorSchemes: s.colorSchemes,
          colorSchemeId: s.colorSchemeId,
          smooth: s.smooth,
          snow: s.snow,
        ),
      ),
    );
    final settings = ref.watch(
      settingsProvider.select(
        (s) => (
          radarArrows: s.radarArrows,
          radarCells: s.radarCells,
          radarLightning: s.radarLightning,
          radarAlerts: s.radarAlerts,
          radarSatellite: s.radarSatellite,
          radarCoverage: s.radarCoverage,
        ),
      ),
    );
    final notifier = ref.read(radarOverlayProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final idle = radar.stackIdle;

    final paletteId = radar.colorSchemes.any((s) => s.id == radar.colorSchemeId)
        ? radar.colorSchemeId
        : (radar.colorSchemes.isEmpty ? null : radar.colorSchemes.first.id);

    final overlays =
        <({String titleKey, bool value, void Function(bool) onChanged})>[
          (
            titleKey: 'radarArrows',
            value: idle ? settings.radarArrows : radar.showArrows,
            onChanged: (v) => _onOverlay(
              idle: idle,
              enable: v,
              persistCold: () => _persistColdOverlay(ref, arrows: v),
              activate: () => notifier.setShowArrows(v),
            ),
          ),
          (
            titleKey: 'radarCells',
            value: idle ? settings.radarCells : radar.showCells,
            onChanged: (v) => _onOverlay(
              idle: idle,
              enable: v,
              persistCold: () => _persistColdOverlay(ref, cells: v),
              activate: () => notifier.setShowCells(v),
            ),
          ),
          (
            titleKey: 'radarLightning',
            value: idle ? settings.radarLightning : radar.showLightning,
            onChanged: (v) => _onOverlay(
              idle: idle,
              enable: v,
              persistCold: () => _persistColdOverlay(ref, lightning: v),
              activate: () => notifier.setShowLightning(v),
            ),
          ),
          (
            titleKey: 'radarAlerts',
            value: idle ? settings.radarAlerts : radar.showAlerts,
            onChanged: (v) => _onOverlay(
              idle: idle,
              enable: v,
              persistCold: () => _persistColdOverlay(ref, alerts: v),
              activate: () => notifier.setShowAlerts(v),
            ),
          ),
          (
            titleKey: 'radarSatellite',
            value: idle ? settings.radarSatellite : radar.showSatellite,
            onChanged: (v) => _onOverlay(
              idle: idle,
              enable: v,
              persistCold: () => _persistColdOverlay(ref, satellite: v),
              activate: () => fireAndForget(
                notifier.setShowSatellite(v),
                'RadarLayersSheet.satellite',
              ),
            ),
          ),
          (
            titleKey: 'radarCoverage',
            value: idle ? settings.radarCoverage : radar.showCoverage,
            onChanged: (v) => _onOverlay(
              idle: idle,
              enable: v,
              persistCold: () => _persistColdOverlay(ref, coverage: v),
              activate: () => notifier.setShowCoverage(v),
            ),
          ),
        ];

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
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('radar'.tr, style: theme.textTheme.titleMedium),
                value: radar.enabled,
                onChanged: (v) => fireAndForget(
                  notifier.setEnabled(v),
                  'RadarLayersSheet.enabled',
                ),
              ),
              const Gap(AppConstants.spacingS),
              Divider(height: 1, color: scheme.outlineVariant),
              const Gap(AppConstants.spacingM),
              Text(
                'radarLayers'.tr,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              for (final overlay in overlays)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(overlay.titleKey.tr),
                  value: overlay.value,
                  onChanged: overlay.onChanged,
                ),
              const Gap(AppConstants.spacingS),
              Divider(height: 1, color: scheme.outlineVariant),
              const Gap(AppConstants.spacingM),
              Text(
                'radarPalette'.tr,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Gap(AppConstants.spacingS),
              if (radar.colorSchemes.isEmpty)
                Text(
                  'radarPaletteDefault'.tr,
                  style: theme.textTheme.bodyMedium,
                )
              else
                DropdownButtonFormField<int>(
                  initialValue: paletteId,
                  isExpanded: true,
                  items: [
                    for (final item in radar.colorSchemes)
                      DropdownMenuItem(
                        value: item.id,
                        child: Text(item.name, overflow: TextOverflow.ellipsis),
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
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => openUrl(AppConstants.libreWxrDataSourcesUrl),
                  child: Text('radarDataSources'.tr),
                ),
              ),
              Text(
                'radarDataSourcesNote'.tr,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _onOverlay({
  required bool idle,
  required bool enable,
  required Future<void> Function() persistCold,
  required void Function() activate,
}) {
  if (!idle) {
    activate();
    return;
  }
  if (enable) {
    activate();
  } else {
    fireAndForget(persistCold(), 'RadarLayersSheet.persistCold');
  }
}

Future<void> _persistColdOverlay(
  WidgetRef ref, {
  bool? arrows,
  bool? cells,
  bool? lightning,
  bool? alerts,
  bool? satellite,
  bool? coverage,
}) {
  return ref
      .read(settingsProvider.notifier)
      .apply(
        (s) => s.copyWith(
          radarEnabled: false,
          radarArrows: arrows ?? s.radarArrows,
          radarCells: cells ?? s.radarCells,
          radarLightning: lightning ?? s.radarLightning,
          radarAlerts: alerts ?? s.radarAlerts,
          radarSatellite: satellite ?? s.radarSatellite,
          radarCoverage: coverage ?? s.radarCoverage,
        ),
      );
}
