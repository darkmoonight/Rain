import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:rain/core/utils/error_sanitizer.dart';

/// Logs an error with optional stack trace in debug builds only.
///
/// [DioException] is logged as type/status without the request URI (lat/lon).
void debugLogError(String context, Object error, [StackTrace? stackTrace]) {
  if (!kDebugMode) return;
  debugPrint('$context: ${_formatError(error)}');
  if (stackTrace != null) debugPrint(stackTrace.toString());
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
  return error.toString();
}
