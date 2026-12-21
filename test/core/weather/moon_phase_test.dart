import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/weather/moon_phase.dart';

void main() {
  group('MoonPhase.fromFraction', () {
    test('names the four principal phases inside a one-day window', () {
      expect(MoonPhase.fromFraction(0), MoonPhase.newMoon);
      expect(MoonPhase.fromFraction(1), MoonPhase.newMoon);
      expect(MoonPhase.fromFraction(0.03), MoonPhase.newMoon);
      expect(MoonPhase.fromFraction(0.25), MoonPhase.firstQuarter);
      expect(MoonPhase.fromFraction(0.5), MoonPhase.fullMoon);
      expect(MoonPhase.fromFraction(0.75), MoonPhase.lastQuarter);
    });

    test('names the intermediate phases between the principal nodes', () {
      expect(MoonPhase.fromFraction(0.12), MoonPhase.waxingCrescent);
      expect(MoonPhase.fromFraction(0.37), MoonPhase.waxingGibbous);
      expect(MoonPhase.fromFraction(0.62), MoonPhase.waningGibbous);
      expect(MoonPhase.fromFraction(0.88), MoonPhase.waningCrescent);
    });

    test('wraps values outside 0–1 and respects the one-day window', () {
      expect(MoonPhase.fromFraction(-0.25), MoonPhase.lastQuarter);
      expect(MoonPhase.fromFraction(1.5), MoonPhase.fullMoon);
      expect(MoonPhase.normalize(-0.25), closeTo(0.75, 1e-9));
      expect(MoonPhase.normalize(1.5), closeTo(0.5, 1e-9));
      expect(MoonPhase.fromFraction(0.0339), MoonPhase.newMoon);
      expect(MoonPhase.fromFraction(0.034), MoonPhase.waxingCrescent);
      expect(MoonPhase.fromFraction(0.25 + 0.0339), MoonPhase.firstQuarter);
      expect(MoonPhase.fromFraction(0.25 + 0.034), MoonPhase.waxingGibbous);
    });
  });

  group('MoonPhase.illumination', () {
    test(
      'is dark at new moon, half at the quarters, and full at full moon',
      () {
        expect(MoonPhase.illumination(0), closeTo(0, 1e-9));
        expect(MoonPhase.illumination(0.25), closeTo(0.5, 1e-9));
        expect(MoonPhase.illumination(0.5), closeTo(1, 1e-9));
        expect(MoonPhase.illuminationPercent(0), 0);
        expect(MoonPhase.illuminationPercent(0.25), 50);
        expect(MoonPhase.illuminationPercent(0.5), 100);
        expect(MoonPhase.illumination(0.75), closeTo(0.5, 1e-9));
        expect(MoonPhase.illuminationPercent(0.75), 50);
      },
    );
  });
}
