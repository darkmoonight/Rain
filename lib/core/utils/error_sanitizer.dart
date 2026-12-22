import 'dart:async';

import 'package:dio/dio.dart';

/// Persistable error codes must not include Dio URIs or lat/lon.
String sanitizeErrorCode(Object error) {
  if (error is DioException) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => 'timeout',
      DioExceptionType.connectionError => 'network_error',
      DioExceptionType.badResponse => 'http_error',
      DioExceptionType.cancel => 'cancelled',
      DioExceptionType.badCertificate => 'certificate_error',
      DioExceptionType.unknown => 'network_error',
    };
  }
  if (error is TimeoutException) return 'timeout';
  if (error is FormatException) return 'parse_error';
  if (error is ArgumentError) return 'invalid_argument';
  return 'unknown_error';
}
