import 'dart:io';

import '../../helpers/fixtures.dart';
import '../../helpers/isar_test_helper.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/migrations/cities_main_backfill_migration.dart';
import 'package:rain/data/models/db.dart';

void main() {
  late TestIsarContext ctx;

  setUp(() async {
    ctx = await openTestIsar();
  });

  tearDown(() async {
    final marker = File(
      '${ctx.directory.path}/${citiesSchemaMarkerFileName()}',
    );
    if (marker.existsSync()) marker.deleteSync();
  });

  test('skips when marker file already exists', () async {
    final marker = File(
      '${ctx.directory.path}/${citiesSchemaMarkerFileName()}',
    );
    await marker.writeAsString('1');
    final settings = Settings();

    final migrated = await performCitiesMainBackfillIfNeeded(
      ctx.isar,
      settings,
      directory: ctx.directory.path,
    );

    expect(migrated, isFalse);
  });

  test('backfills main location as top card when list is empty', () async {
    final settings = Settings();
    await seedMainWeatherCache(
      ctx.isar,
      weather: sampleWeatherForecast(),
      location: sampleGeoPlace(),
    );

    final migrated = await performCitiesMainBackfillIfNeeded(
      ctx.isar,
      settings,
      directory: ctx.directory.path,
    );

    expect(migrated, isTrue);
    expect(
      File('${ctx.directory.path}/${citiesSchemaMarkerFileName()}')
          .existsSync(),
      isTrue,
    );

    final cards = await ctx.isar.weatherCards.where().sortByIndex().findAll();
    expect(cards, hasLength(1));
    expect(cards.first.city, 'Moscow');
    expect(cards.first.index, 0);
    expect(cards.first.lat, 55.75);
  });

  test('writes marker without inserting when matching card exists', () async {
    final settings = Settings();
    await seedMainWeatherCache(
      ctx.isar,
      weather: sampleWeatherForecast(),
      location: sampleGeoPlace(),
    );
    await seedSavedPlace(ctx.isar, completeSavedPlace(index: 0));

    final migrated = await performCitiesMainBackfillIfNeeded(
      ctx.isar,
      settings,
      directory: ctx.directory.path,
    );

    expect(migrated, isTrue);
    final cards = await ctx.isar.weatherCards.where().findAll();
    expect(cards, hasLength(1));
  });

  test('is idempotent on second run', () async {
    final settings = Settings();
    await seedMainWeatherCache(
      ctx.isar,
      weather: sampleWeatherForecast(),
      location: sampleGeoPlace(),
    );

    await performCitiesMainBackfillIfNeeded(
      ctx.isar,
      settings,
      directory: ctx.directory.path,
    );
    final second = await performCitiesMainBackfillIfNeeded(
      ctx.isar,
      settings,
      directory: ctx.directory.path,
    );

    expect(second, isFalse);
    final cards = await ctx.isar.weatherCards.where().findAll();
    expect(cards, hasLength(1));
    expect(AppConstants.citiesSchemaVersion, 1);
  });
}
