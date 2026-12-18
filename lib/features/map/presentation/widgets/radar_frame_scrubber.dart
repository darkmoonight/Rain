import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/models/librewxr_weather_maps.dart';
import 'package:rain/i18n/tr.dart';

/// Compact timeline control for LibreWXR past + nowcast (or satellite) frames.
class RadarFrameScrubber extends StatelessWidget {
  const RadarFrameScrubber({
    super.key,
    required this.frames,
    required this.selectedIndex,
    required this.onSelected,
    required this.autoplay,
    required this.onToggleAutoplay,
    required this.onOpenLayers,
    this.loading = false,
    this.satelliteMode = false,
  });

  final List<LibreWxrRadarFrame> frames;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool autoplay;
  final VoidCallback onToggleAutoplay;
  final VoidCallback onOpenLayers;
  final bool loading;
  final bool satelliteMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasFrames = frames.isNotEmpty;
    final index = hasFrames ? selectedIndex.clamp(0, frames.length - 1) : 0;
    final frame = hasFrames ? frames[index] : null;
    final label = frame == null
        ? null
        : DateFormat.Hm().format(
            DateTime.fromMillisecondsSinceEpoch(
              frame.time * 1000,
              isUtc: true,
            ).toLocal(),
          );
    final kind = satelliteMode
        ? 'radarSatellite'.tr
        : (frame?.isNowcast == true ? 'radarNowcast'.tr : 'radar'.tr);

    return Material(
      elevation: AppConstants.elevationLow,
      color: scheme.surface.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacingS,
          AppConstants.spacingS,
          AppConstants.spacingS,
          AppConstants.spacingS,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'radarPlay'.tr,
                  onPressed: frames.length > 1 ? onToggleAutoplay : null,
                  icon: Icon(
                    autoplay ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          hasFrames ? kind : 'radarLayers'.tr,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (label != null) ...[
                        const Gap(AppConstants.spacingS),
                        Text(label, style: theme.textTheme.titleSmall),
                      ],
                      if (loading) ...[
                        const Gap(AppConstants.spacingS),
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'radarLayers'.tr,
                  onPressed: onOpenLayers,
                  icon: const Icon(Icons.layers_outlined),
                ),
              ],
            ),
            if (hasFrames)
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 7,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 14,
                  ),
                ),
                child: Slider(
                  min: 0,
                  max: (frames.length - 1).toDouble(),
                  divisions: frames.length > 1 ? frames.length - 1 : null,
                  value: index.toDouble(),
                  onChanged: (value) => onSelected(value.round()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
