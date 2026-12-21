import 'dart:math' as math;

/// Named lunar phases from a moon-phase fraction.
enum MoonPhase {
  newMoon,
  waxingCrescent,
  firstQuarter,
  waxingGibbous,
  fullMoon,
  waningGibbous,
  lastQuarter,
  waningCrescent;

  static const double _nodeWindow = 0.0339;

  /// Maps a phase fraction to the nearest named phase.
  static MoonPhase fromFraction(double phase) {
    final p = normalize(phase);
    if (_near(p, 0) || _near(p, 1)) return MoonPhase.newMoon;
    if (_near(p, 0.25)) return MoonPhase.firstQuarter;
    if (_near(p, 0.5)) return MoonPhase.fullMoon;
    if (_near(p, 0.75)) return MoonPhase.lastQuarter;
    if (p < 0.25) return MoonPhase.waxingCrescent;
    if (p < 0.5) return MoonPhase.waxingGibbous;
    if (p < 0.75) return MoonPhase.waningGibbous;
    return MoonPhase.waningCrescent;
  }

  /// Illuminated fraction of the lunar disk.
  static double illumination(double phase) {
    final p = normalize(phase);
    return (1 - math.cos(2 * math.pi * p)) / 2;
  }

  /// Illumination as a whole percent.
  static int illuminationPercent(double phase) =>
      (illumination(phase) * 100).round().clamp(0, 100);

  /// Wraps a phase fraction into one lunar cycle.
  static double normalize(double phase) {
    final wrapped = phase % 1;
    return wrapped < 0 ? wrapped + 1 : wrapped;
  }

  static bool _near(double phase, double node) =>
      (phase - node).abs() <= _nodeWindow;
}
