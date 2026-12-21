import 'dart:async';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:rain/core/network/rain_dio.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/geo_coordinates.dart';
import 'package:rain/core/utils/http_request.dart';
import 'package:rain/data/datasources/json_isolate_parsers.dart';
import 'package:rain/data/models/air_quality_api.dart';

/// Fetches air quality forecast data from the Open-Meteo Air Quality API.
class AirQualityRemoteDatasource {
  AirQualityRemoteDatasource({
    required this.dio,
    this.timeout = rainHttpTimeout,
  });

  final Dio dio;

  /// Hard deadline for the AQ GET. Defaults to the shared Rain HTTP timeout.
  final Duration timeout;

  final Map<String, Future<AirQualityDataApi?>> _inFlight = {};

  static const _baseUrl =
      'https://air-quality-api.open-meteo.com/v1/air-quality'
      '?hourly=european_aqi,us_aqi,pm2_5,pm10,ozone,carbon_monoxide,nitrogen_dioxide,sulphur_dioxide'
      '&forecast_days=7&timezone=auto';

  /// Returns a 7-day hourly forecast for [lat]/[lon], or null on any failure.
  ///
  /// Air quality is optional: connection errors must never fail the weather fetch.
  /// Identical in-flight coordinates share one request.
  Future<AirQualityDataApi?> fetchAirQuality(double lat, double lon) {
    if (!GeoCoordinates.isValid(lat, lon)) return Future.value(null);
    final key = '$lat,$lon';
    final existing = _inFlight[key];
    if (existing != null) return existing;

    final future = _fetchAirQualityOnce(lat, lon);
    _inFlight[key] = future;
    future.whenComplete(() {
      if (identical(_inFlight[key], future)) {
        _inFlight.remove(key);
      }
    });
    return future;
  }

  Future<AirQualityDataApi?> _fetchAirQualityOnce(
    double lat,
    double lon,
  ) async {
    try {
      final response = await getWithDeadline(
        dio,
        '$_baseUrl&latitude=$lat&longitude=$lon',
        timeout: timeout,
        options: Options(responseType: ResponseType.plain),
      );
      final payload = response.data;
      return await Isolate.run(() => decodeAirQualityPayload(payload));
    } catch (e, stackTrace) {
      // Soft-fail: log without stack spam for expected offline / timeout / refused hosts.
      if (e is DioException || e is TimeoutException) {
        debugLogError('AirQualityRemoteDatasource.fetchAirQuality', e);
      } else {
        debugLogError(
          'AirQualityRemoteDatasource.fetchAirQuality',
          e,
          stackTrace,
        );
      }
      return null;
    }
  }
}
