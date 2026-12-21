import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:rain/core/utils/error_sanitizer.dart';

/// Logs an error with optional stack trace in debug builds only.
///
/// [DioException] is logged as type/status without the request URI (lat/lon).
/// [TimeoutException] is logged as a one-line timeout without a stack trace.
void debugLogError(String context, Object error, [StackTrace? stackTrace]) {
  if (!kDebugMode) return;
  debugPrint('$context: ${_formatError(error)}');
  if (stackTrace != null &&
      error is! DioException &&
      error is! TimeoutException) {
    debugPrint(stackTrace.toString());
  }
}

String _formatError(Object error) {
  if (error is DioException) {
    final status = error.response?.statusCode;
    final code = sanitizeErrorCode(error);
    final type = error.type.name;
    return status == null
        ? 'DioException($type, $code)'
        : 'DioException($type, $code, status=$status)';
  }
  if (error is TimeoutException) {
    return 'TimeoutException(${error.message ?? 'timeout'})';
  }
  if (error is FormatException) {
    return 'FormatException(${error.message})';
  }
  return error.toString();
}
