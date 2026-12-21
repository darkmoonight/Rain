import 'dart:convert';
import 'dart:isolate';

import 'package:rain/data/mappers/librewxr_mapper.dart';
import 'package:rain/data/models/air_quality_api.dart';
import 'package:rain/data/models/weather_api.dart';
import 'package:rain/domain/entities/radar.dart';

/// Top-level parsers for [Isolate.run] / [compute] (must not capture state).

WeatherDataApi parseWeatherDataApiJson(Map<String, dynamic> json) =>
    WeatherDataApi.fromJson(json);

AirQualityDataApi parseAirQualityDataApiJson(Map<String, dynamic> json) =>
    AirQualityDataApi.fromJson(json);

/// Decodes a JSON string or map and parses weather on a background isolate.
WeatherDataApi decodeWeatherPayload(Object? data) =>
    parseWeatherDataApiJson(asJsonMap(_decodeJson(data)));

/// Runs [decodeWeatherPayload] on a background isolate.
///
/// Kept top-level so the isolate closure cannot capture unsendable locals
/// from the caller.
Future<WeatherDataApi> decodeWeatherPayloadInIsolate(Object? data) {
  return Isolate.run(() => decodeWeatherPayload(data));
}

/// Decodes a JSON string or map and parses air quality on a background isolate.
AirQualityDataApi decodeAirQualityPayload(Object? data) =>
    parseAirQualityDataApiJson(asJsonMap(_decodeJson(data)));

Object? _decodeJson(Object? data) {
  if (data is String) return jsonDecode(data);
  return data;
}

LibreWxrWeatherMaps parseRadarMapsPayload(Object? data) =>
    radarMapsFromJson(asJsonMap(_decodeJson(data)));

Future<LibreWxrWeatherMaps> parseRadarMapsPayloadInIsolate(Object? data) {
  return Isolate.run(() => parseRadarMapsPayload(data));
}

Future<List<LibreWxrAlertFeature>> parseRadarAlertsPayloadInIsolate(
  Object? data,
) {
  return Isolate.run(
    () => radarAlertsFromGeoJson(asJsonMap(_decodeJson(data))),
  );
}

Future<List<LibreWxrLightningStrike>> parseRadarLightningPayloadInIsolate(
  Object? data,
) {
  return Isolate.run(
    () => radarLightningFromGeoJson(asJsonMap(_decodeJson(data))),
  );
}

Future<List<LibreWxrStormCell>> parseRadarStormCellsPayloadInIsolate(
  Object? data,
) {
  return Isolate.run(
    () => radarStormCellsFromGeoJson(asJsonMap(_decodeJson(data))),
  );
}

Future<Map<String, dynamic>> decodeJsonMapInIsolate(String raw) {
  return Isolate.run(() => asJsonMap(jsonDecode(raw)));
}

/// Normalizes Dio/JSON decode output to [Map<String, dynamic>].
Map<String, dynamic> asJsonMap(dynamic data) {
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  throw const FormatException('Expected JSON object');
}
