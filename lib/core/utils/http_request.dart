import 'dart:async';

import 'package:dio/dio.dart';

/// Cancels the Dio request when the deadline expires.
Future<Response<T>> getWithDeadline<T>(
  Dio dio,
  String path, {
  Options? options,
  Duration timeout = const Duration(seconds: 15),
  CancelToken? cancelToken,
}) {
  final token = cancelToken ?? CancelToken();
  return dio
      .get<T>(path, options: options, cancelToken: token)
      .timeout(
        timeout,
        onTimeout: () {
          if (!token.isCancelled) {
            token.cancel('Request deadline exceeded');
          }
          throw TimeoutException('Request deadline exceeded', timeout);
        },
      );
}
