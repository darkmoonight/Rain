import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/utils/fire_and_forget.dart';

void main() {
  test('fireAndForget completes when the future fails', () async {
    fireAndForget(Future<void>.error(StateError('boom')), 'test');
    await Future<void>.delayed(Duration.zero);
  });
}
