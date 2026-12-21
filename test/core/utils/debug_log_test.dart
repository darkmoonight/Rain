import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/error_sanitizer.dart';

void main() {
  test('debugLogError prints context and error in debug mode', () {
    final messages = <String>[];
    final previousDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) messages.add(message);
    };
    addTearDown(() => debugPrint = previousDebugPrint);

    debugLogError('Weather fetch', StateError('boom'));

    expect(messages.any((line) => line.contains('Weather fetch')), isTrue);
    expect(messages.any((line) => line.contains('boom')), isTrue);
  });

  test('debugLogError omits stack traces for TimeoutException', () {
    final messages = <String>[];
    final previousDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) messages.add(message);
    };
    addTearDown(() => debugPrint = previousDebugPrint);

    debugLogError(
      'WeatherRemoteDatasource.fetchWeather',
      TimeoutException('Request deadline exceeded'),
      StackTrace.current,
    );

    expect(messages, hasLength(1));
    expect(messages.single, contains('TimeoutException'));
    expect(messages.single, isNot(contains('#0')));
  });

  test('sanitizeErrorCode maps TimeoutException to timeout', () {
    expect(
      sanitizeErrorCode(TimeoutException('Request deadline exceeded')),
      'timeout',
    );
  });
}
