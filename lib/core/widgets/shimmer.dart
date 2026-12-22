import 'package:material_ui/material_ui.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/widgets/shimmer_bone.dart';
import 'package:shimmer/shimmer.dart';

class MyShimmer extends StatelessWidget {
  const MyShimmer({super.key, required this.height, this.margin});

  final double height;
  final EdgeInsets? margin;

  /// Opaque mask; the shimmer gradient supplies the visible tones.
  static Color shimmerMaskColor(BuildContext context) => Colors.white;

  static Color _surfaceTone(
    BuildContext context, {
    required double onSurfaceAlpha,
    double primaryAlpha = 0,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).cardColor;
    var tone = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: onSurfaceAlpha),
      background,
    );
    if (primaryAlpha > 0) {
      tone = Color.alphaBlend(
        scheme.primary.withValues(alpha: primaryAlpha),
        tone,
      );
    }
    return tone;
  }

  static (Color base, Color highlight) shimmerGradientColors(
    BuildContext context,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return (
        _surfaceTone(context, onSurfaceAlpha: 0.05),
        _surfaceTone(context, onSurfaceAlpha: 0.10, primaryAlpha: 0.06),
      );
    }
    return (
      _surfaceTone(context, onSurfaceAlpha: 0.04),
      _surfaceTone(context, onSurfaceAlpha: 0.08, primaryAlpha: 0.05),
    );
  }

  static Widget wrap(BuildContext context, Widget child) {
    final (base, highlight) = shimmerGradientColors(context);
    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) =>
      wrap(context, _buildPlaceholder(context));

  Widget _buildPlaceholder(BuildContext context) => Container(
    margin: margin,
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      color: shimmerMaskColor(context),
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
    ),
  );
}

class MainWeatherLoadingShimmer extends StatelessWidget {
  const MainWeatherLoadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final bone = ShimmerBone.placeholderColor(context);
    return MyShimmer.wrap(
      context,
      ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _bone(context, bone, 200),
          _bone(
            context,
            bone,
            130,
            margin: const EdgeInsets.symmetric(vertical: 15),
          ),
          _bone(context, bone, 90, margin: const EdgeInsets.only(bottom: 15)),
          _bone(context, bone, 400, margin: const EdgeInsets.only(bottom: 15)),
          _bone(context, bone, 450, margin: const EdgeInsets.only(bottom: 15)),
        ],
      ),
    );
  }

  Widget _bone(
    BuildContext context,
    Color bone,
    double height, {
    EdgeInsets? margin,
  }) => Padding(
    padding: margin ?? EdgeInsets.zero,
    child: ShimmerBone(
      width: double.infinity,
      height: height,
      color: bone,
      borderRadius: AppConstants.borderRadiusXLarge,
    ),
  );
}
