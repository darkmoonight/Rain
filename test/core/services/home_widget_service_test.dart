import 'dart:convert';

import '../../helpers/fake_home_widget.dart';

import '../../helpers/fake_path_provider.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/isar_test_helper.dart';
import '../../helpers/test_bootstrap.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/network/rain_dio.dart';
import 'package:rain/core/services/asset_cache_service.dart';
import 'package:rain/core/services/home_widget_service.dart';
import 'package:rain/data/datasources/weather_local_datasource.dart';
import 'package:rain/data/datasources/weather_remote_datasource.dart';
import 'package:rain/data/repositories/cities_repository.dart';
import 'package:rain/data/repositories/location_cache_repository.dart';
import 'package:rain/data/repositories/weather_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    installFakePathProvider();
    installFakeHomeWidget();
  });

  group('HomeWidgetService', () {
    late TestBootstrapContext ctx;
    late HomeWidgetService service;

    setUp(() async {
      ctx = await createTestBootstrap();
      final isar = ctx.isarContext.isar;
      final remote = WeatherRemoteDatasource(dio: createRainDio());
      service = HomeWidgetService(
        AssetCacheService(),
        weatherRepository: IsarWeatherRepository(
          remote,
          WeatherLocalDatasource(isar),
        ),
        citiesRepository: IsarCitiesRepository(isar, remote),
        locationCacheRepository: IsarLocationCacheRepository(isar),
      );
    });

    Future<bool> update() => service.update(ctx.bootstrap.settings, null);

    test('update returns true when cache is empty', () async {
      final result = await update();

      expect(result, isTrue);
    });

    test('update handles seeded weather cache', () async {
      await seedWeatherForecast(
        ctx.isarContext.isar,
        weather: sampleWeatherForecast(),
        location: sampleGeoPlace(),
      );

      final result = await update();

      expect(result, isTrue);
    });

    test('update writes condition into widget_bundle', () async {
      await seedWeatherForecast(
        ctx.isarContext.isar,
        weather: sampleWeatherForecast(),
        location: sampleGeoPlace(),
      );

      await update();

      final raw = savedWidgetData['widget_bundle'] as String?;
      expect(raw, isNotNull);
      final current = jsonDecode(raw!)['current'] as Map<String, dynamic>;
      expect(current['condition'], isA<String>());
      expect((current['condition'] as String).isNotEmpty, isTrue);
      expect(current['temperature'], isNotNull);
    });

    test('update writes per-theme widget color prefs', () async {
      await ctx.patchSettings(
        (s) => s.copyWith(
          widgetBackgroundColorLight: '#111111',
          widgetBackgroundColorDark: '#222222',
          widgetTextColorLight: '#333333',
          widgetTextColorDark: '#444444',
        ),
      );

      await service.update(ctx.bootstrap.settings, null);

      expect(savedWidgetData['background_color_light'], '#111111');
      expect(savedWidgetData['background_color_dark'], '#222222');
      expect(savedWidgetData['text_color_light'], '#333333');
      expect(savedWidgetData['text_color_dark'], '#444444');
    });

    test(
      'update writes widget theme prefs for native palette resolution',
      () async {
        await ctx.patchSettings((s) => s.copyWith(theme: 'dark'));

        await service.update(ctx.bootstrap.settings, null);

        expect(savedWidgetData['widget_theme_mode'], 'dark');
      },
    );

    test(
      'update writes widget data before requesting widget refresh',
      () async {
        await seedWeatherForecast(
          ctx.isarContext.isar,
          weather: sampleWeatherForecast(),
          location: sampleGeoPlace(),
        );

        homeWidgetCallLog.clear();
        await update();

        final firstUpdateIndex = homeWidgetCallLog.indexOf('updateWidget');
        expect(firstUpdateIndex, greaterThan(0));
        expect(
          homeWidgetCallLog.sublist(firstUpdateIndex),
          everyElement('updateWidget'),
        );
        expect(
          homeWidgetCallLog.sublist(0, firstUpdateIndex),
          everyElement(isNot('updateWidget')),
        );
      },
    );

    test('update uses saved city when widgetPlaceId is set', () async {
      await seedWeatherForecast(
        ctx.isarContext.isar,
        weather: sampleWeatherForecast(),
        location: sampleGeoPlace(),
      );
      final place = await seedWeatherCard(
        ctx.isarContext.isar,
        completeSavedPlace().copyWith(
          city: 'Widget City',
          district: 'District',
        ),
      );
      await ctx.patchSettings((s) => s.copyWith(widgetPlaceId: place.id));

      await service.update(ctx.bootstrap.settings, null);

      final raw = savedWidgetData['widget_bundle'] as String?;
      expect(raw, isNotNull);
      final current = jsonDecode(raw!)['current'] as Map<String, dynamic>;
      expect(current['location'], contains('Widget City'));
    });
  });
}
