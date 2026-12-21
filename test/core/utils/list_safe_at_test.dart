import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/utils/list_safe_at.dart';

void main() {
  group('SafeAt', () {
    test('returns the element when the index is in range', () {
      expect(['a', 'b'].at(1), 'b');
    });

    test('returns null for missing list, negative, or overflow index', () {
      const List<String>? missing = null;
      expect(missing.at(0), isNull);
      expect(['a'].at(-1), isNull);
      expect(['a'].at(1), isNull);
    });
  });
}
