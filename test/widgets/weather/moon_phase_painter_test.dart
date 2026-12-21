import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rain/core/weather/moon_phase.dart';
import 'package:rain/features/weather/presentation/widgets/moon_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('moon painter lights the expected side and fraction', () async {
    const phases = <double>[0.40, 0.55, 0.75, 0.88];
    for (final phase in phases) {
      final sample = await _sampleMoon(phase);
      final expected = MoonPhase.illumination(phase);
      expect(
        sample.litFraction,
        closeTo(expected, 0.12),
        reason: 'phase $phase illumination',
      );

      if (phase < 0.5) {
        expect(
          sample.rightLit,
          greaterThan(sample.leftLit),
          reason: 'waxing phase $phase is lit on the right',
        );
      } else if (phase > 0.5) {
        expect(
          sample.leftLit,
          greaterThan(sample.rightLit),
          reason: 'waning phase $phase is lit on the left',
        );
      }
    }
  });
}

class _MoonSample {
  const _MoonSample({
    required this.litFraction,
    required this.leftLit,
    required this.rightLit,
  });

  final double litFraction;
  final int leftLit;
  final int rightLit;
}

Future<_MoonSample> _sampleMoon(double phase) async {
  const size = 64.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  MoonPhasePainter(
    phase: phase,
    lit: const Color(0xFFFFFFFF),
    dark: const Color(0xFF000000),
    outline: const Color(0xFF000000),
  ).paint(canvas, const Size(size, size));
  final image = await recorder.endRecording().toImage(
    size.toInt(),
    size.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final pixels = bytes!.buffer.asUint8List();

  var lit = 0;
  var disk = 0;
  var leftLit = 0;
  var rightLit = 0;
  const center = size / 2;
  const radius = size / 2 - 1;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final dx = x + 0.5 - center;
      final dy = y + 0.5 - center;
      if (dx * dx + dy * dy > radius * radius) continue;
      disk++;
      final offset = (y * size.toInt() + x) * 4;
      final bright = pixels[offset] > 200;
      if (!bright) continue;
      lit++;
      if (x < center) {
        leftLit++;
      } else {
        rightLit++;
      }
    }
  }

  return _MoonSample(
    litFraction: disk == 0 ? 0 : lit / disk,
    leftLit: leftLit,
    rightLit: rightLit,
  );
}
