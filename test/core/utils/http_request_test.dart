import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/utils/http_request.dart';

void main() {
  test('getWithDeadline cancels and throws TimeoutException', () async {
    final hang = Completer<void>();
    addTearDown(() {
      if (!hang.isCompleted) hang.complete();
    });
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            await hang.future;
            handler.resolve(
              Response(requestOptions: options, data: 'ok', statusCode: 200),
            );
          },
        ),
      );

    await expectLater(
      getWithDeadline(
        dio,
        'https://example.test/forecast',
        timeout: const Duration(milliseconds: 50),
      ),
      throwsA(
        isA<TimeoutException>().having(
          (error) => error.message,
          'message',
          'Request deadline exceeded',
        ),
      ),
    );
  });
}
