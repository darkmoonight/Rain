import '../../../helpers/test_bootstrap.dart';
import '../../../helpers/widget_test_harness.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:rain/domain/entities/radar.dart';
import 'package:rain/features/map/application/radar_overlay_notifier.dart';
import 'package:rain/features/map/application/radar_overlay_state.dart';
import 'package:rain/features/map/presentation/widgets/map_radar_layers.dart';

class _SeededRadarOverlayNotifier extends RadarOverlayNotifier {
  _SeededRadarOverlayNotifier(this._seed);

  final RadarOverlayState _seed;

  @override
  RadarOverlayState build() => _seed;

  void showUnrelatedAlerts() {
    state = state.copyWith(
      alerts: [
        LibreWxrAlertFeature(
          title: 'Flood',
          severity: 'Severe',
          description: 'Water',
          ring: [
            [0, 0],
            [1, 0],
            [1, 1],
            [0, 0],
          ],
        ),
      ],
      showAlerts: true,
    );
  }

  void selectNextFrame() {
    state = state.copyWith(
      frames: const [
        LibreWxrRadarFrame(time: 1000, path: '/v2/radar/1000'),
        LibreWxrRadarFrame(time: 2000, path: '/v2/radar/2000'),
      ],
      selectedIndex: 1,
    );
  }
}

void main() {
  late TestBootstrapContext ctx;
  late _SeededRadarOverlayNotifier overlay;

  const frame = LibreWxrRadarFrame(time: 1000, path: '/v2/radar/1000');

  setUp(() async {
    ctx = await createTestBootstrap();
    overlay = _SeededRadarOverlayNotifier(
      const RadarOverlayState(
        enabled: true,
        host: 'https://tile.librewxr.net',
        frames: [frame],
      ),
    );
  });

  Future<void> pumpRadarLayer(WidgetTester tester) {
    return pumpRainWidget(
      tester,
      const FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(55.75, 37.62),
          initialZoom: 3,
        ),
        children: [RadarTileLayer()],
      ),
      bootstrap: ctx.bootstrap,
      overrides: [radarOverlayProvider.overrideWith(() => overlay)],
    );
  }

  testWidgets('RadarTileLayer ignores unrelated overlay field updates', (
    tester,
  ) async {
    await pumpRadarLayer(tester);
    await tester.pump();

    final first = tester.element(find.byType(RadarTileLayer));
    overlay.showUnrelatedAlerts();
    await tester.pump();

    expect(tester.element(find.byType(RadarTileLayer)), same(first));
    expect(first.dirty, isFalse);
  });

  testWidgets('RadarTileLayer rebuilds when the selected frame changes', (
    tester,
  ) async {
    await pumpRadarLayer(tester);
    await tester.pump();

    overlay.selectNextFrame();
    await tester.pump();

    expect(find.byType(RadarTileLayer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
