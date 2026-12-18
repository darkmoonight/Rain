import 'dart:async';

import 'package:dio/dio.dart';

/// GET with a hard deadline; cancels the Dio request when time runs out.
Future<Response<T>> getWithDeadline<T>(
  Dio dio,
  String path, {
  Options? options,
  Duration timeout = const Duration(seconds: 15),
}) {
  final cancelToken = CancelToken();
  return dio
      .get<T>(path, options: options, cancelToken: cancelToken)
      .timeout(
        timeout,
        onTimeout: () {
          cancelToken.cancel('Request deadline exceeded');
          throw TimeoutException('Request deadline exceeded', timeout);
        },
      );
}
