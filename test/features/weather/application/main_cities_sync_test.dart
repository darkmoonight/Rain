import '../../../helpers/fixtures.dart';
import '../../../helpers/test_bootstrap.dart';
import '../../../helpers/widget_test_harness.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/features/weather/application/main_cities_sync.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/domain/entities/entities.dart';

void main() {
  group('MainCitiesSync', () {
    late TestBootstrapContext ctx;

    setUp(() async {
      ctx = await createTestBootstrap();
      setTestConnectivity(true);
    });

    tearDown(() async {
      await ctx.dispose();
    });

    test('upsertCitiesFromMain creates top card from forecast', () async {
      final container = createTestContainer(
        bootstrap: ctx.bootstrap,
        overrides: [
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final forecast = sampleWeatherForecast();
      const location = GeoPlace(
        lat: 55.75,
        lon: 37.62,
        city: 'Moscow',
        district: 'Central',
      );

      await container
          .read(mainCitiesSyncProvider)
          .upsertCitiesFromMain(
            forecast: forecast,
            location: location,
            createIfMissing: true,
          );

      final cards = container.read(citiesNotifierProvider).cards;
      expect(cards, isNotEmpty);
      expect(cards.first.city, 'Moscow');
    });
  });
}
