import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/data/models/db.dart';

/// Marker filename for the one-shot main→cities backfill.
String citiesSchemaMarkerFileName([
  int version = AppConstants.citiesSchemaVersion,
]) => 'cities_schema_v$version';

/// One-shot: copy main location into cities when missing.
///
/// Completion is a marker file in [directory]; idempotent via coordinate dedupe.
/// Returns true when the migration ran.
Future<bool> performCitiesMainBackfillIfNeeded(
  Isar isar,
  Settings settings, {
  required String directory,
}) async {
  final marker = File('$directory/${citiesSchemaMarkerFileName()}');
  if (await marker.exists()) {
    return false;
  }

  final location =
      await isar.locationCaches.where().findFirst() ?? LocationCache();
  final main = await isar.mainWeatherCaches.where().findFirst();
  final cards = await isar.weatherCards.where().sortByIndex().findAll();

  final lat = location.lat;
  final lon = location.lon;
  final hasMainPlace = lat != null && lon != null && main != null;
  final alreadyPresent =
      hasMainPlace &&
      cards.any((card) => GeoCoordinates.same(card.lat, card.lon, lat, lon));

  if (hasMainPlace && !alreadyPresent) {
    await isar.writeTxn(() async {
      final inserted = WeatherCard.fromMainAndLocation(main, location);
      final next = <WeatherCard>[inserted, ...cards];
      for (var i = 0; i < next.length; i++) {
        next[i].index = i;
        await isar.weatherCards.put(next[i]);
      }
    });
  }

  await marker.writeAsString('${AppConstants.citiesSchemaVersion}');
  return true;
}
