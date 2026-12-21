import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/weather/moon_phase.dart';
import 'package:rain/core/weather/weather_icon_theme.dart';
import 'package:rain/features/weather/presentation/widgets/astro_time_column.dart';
import 'package:rain/i18n/tr.dart';

/// Moonrise and moonset times.
class MoonCard extends ConsumerWidget {
  const MoonCard({super.key, this.moonrise, this.moonset});

  final String? moonrise;
  final String? moonset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rise = moonrise?.trim() ?? '';
    final set = moonset?.trim() ?? '';

    ref.watch(unitFormatProvider);
    final statusData = ref.watch(statusDataProvider);
    final textTheme = Theme.of(context).textTheme;
    final themeId = ref.watch(
      settingsProvider.select((s) => s.weatherIconTheme),
    );
    return Row(
      spacing: AppConstants.spacingM,
      children: [
        AstroTimeColumn(
          label: 'moonrise'.tr,
          time: _formatMoonTime(statusData.getTimeFormat, rise),
          imagePath: WeatherIconTheme.asset('moonrise.png', themeId: themeId),
          labelStyle: textTheme.titleSmall,
          timeStyle: textTheme.titleLarge,
        ),
        AstroTimeColumn(
          label: 'moonset'.tr,
          time: _formatMoonTime(statusData.getTimeFormat, set),
          imagePath: WeatherIconTheme.asset('moonset.png', themeId: themeId),
          labelStyle: textTheme.titleSmall,
          timeStyle: textTheme.titleLarge,
        ),
      ],
    );
  }

  String _formatMoonTime(String Function(String) format, String value) =>
      value.isEmpty ? '—' : format(value);
}

class MoonPhaseCaption extends StatelessWidget {
  const MoonPhaseCaption({super.key, required this.phase});

  final double phase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(
            AppConstants.iconSizeLarge,
            AppConstants.iconSizeLarge,
          ),
          painter: MoonPhasePainter(
            phase: phase,
            lit: theme.colorScheme.onSurface,
            dark: theme.colorScheme.surfaceContainerHighest,
            outline: theme.colorScheme.outlineVariant,
          ),
        ),
        const SizedBox(width: AppConstants.spacingS),
        Text(
          t.moon_phase_label(
            phase: moonPhaseName(MoonPhase.fromFraction(phase)),
            percent: MoonPhase.illuminationPercent(phase),
          ),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

String moonPhaseName(MoonPhase phase) => switch (phase) {
  MoonPhase.newMoon => t.moon_new,
  MoonPhase.waxingCrescent => t.moon_waxing_crescent,
  MoonPhase.firstQuarter => t.moon_first_quarter,
  MoonPhase.waxingGibbous => t.moon_waxing_gibbous,
  MoonPhase.fullMoon => t.moon_full,
  MoonPhase.waningGibbous => t.moon_waning_gibbous,
  MoonPhase.lastQuarter => t.moon_last_quarter,
  MoonPhase.waningCrescent => t.moon_waning_crescent,
};

/// Draws the illuminated portion of the Moon.
class MoonPhasePainter extends CustomPainter {
  const MoonPhasePainter({
    required this.phase,
    required this.lit,
    required this.dark,
    required this.outline,
  });

  final double phase;
  final Color lit;
  final Color dark;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(center, radius, Paint()..color = dark);

    final p = MoonPhase.normalize(phase);
    final waxing = p <= 0.5;
    final illumination = MoonPhase.illumination(p);
    if (illumination > 0.01) {
      canvas.save();
      canvas.clipPath(Path()..addOval(rect));
      final litPaint = Paint()..color = lit;
      if (illumination >= 0.99) {
        canvas.drawCircle(center, radius, litPaint);
      } else {
        // Boundary between the lit and dark sides.
        final terminator = radius * math.cos(2 * math.pi * p).abs();
        final path = Path()
          ..moveTo(center.dx, center.dy - radius)
          ..arcTo(rect, -math.pi / 2, waxing ? math.pi : -math.pi, false)
          ..arcTo(
            Rect.fromCenter(
              center: center,
              width: terminator * 2,
              height: radius * 2,
            ),
            math.pi / 2,
            waxing
                ? (p < 0.25 ? -math.pi : math.pi)
                : (p > 0.75 ? math.pi : -math.pi),
            false,
          )
          ..close();
        canvas.drawPath(path, litPaint);
      }
      canvas.restore();
    }

    canvas.drawCircle(
      center,
      radius - 0.5,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant MoonPhasePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.lit != lit ||
      oldDelegate.dark != dark ||
      oldDelegate.outline != outline;
}
