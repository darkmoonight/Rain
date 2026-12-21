import 'package:flutter_test/flutter_test.dart';
import 'package:rain/domain/entities/radar.dart';
import 'package:rain/features/map/presentation/widgets/radar_alert_sheet.dart';
import 'package:rain/i18n/strings.g.dart';

import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(initTestEnvironment);

  test('hazard tags are stable keys with localized labels', () async {
    await LocaleSettings.setLocale(AppLocale.enUs);
    final alert = LibreWxrAlertFeature(
      title: 'Winter storm warning',
      severity: 'Severe',
      description: 'Heavy snow and freezing rain.',
      ring: const [
        [0, 0],
        [1, 0],
        [1, 1],
        [0, 0],
      ],
    );

    expect(alert.hazardTags, contains('winter'));
    expect(radarHazardLabel('winter'), 'Winter');
    expect(radarHazardLabel('air_quality'), 'Air quality');

    await LocaleSettings.setLocale(AppLocale.ruRu);
    expect(radarHazardLabel('winter'), 'Зимние');
    expect(radarHazardLabel('flood'), 'Паводок');
    await LocaleSettings.setLocale(AppLocale.enUs);
  });
}
