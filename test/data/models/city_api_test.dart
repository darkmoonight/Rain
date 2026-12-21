import 'package:flutter_test/flutter_test.dart';
import 'package:rain/data/models/city_api.dart';

void main() {
  group('CityApi.fromJson', () {
    test('deserializes results list', () {
      final api = CityApi.fromJson({
        'results': [
          {
            'admin1': 'Moscow Oblast',
            'name': 'Moscow',
            'latitude': 55.75,
            'longitude': 37.62,
          },
        ],
      });

      expect(api.results, hasLength(1));
      expect(api.results.first.name, 'Moscow');
      expect(api.results.first.admin1, 'Moscow Oblast');
      expect(api.results.first.latitude, 55.75);
      expect(api.results.first.longitude, 37.62);
    });

    test('returns empty list when results is null', () {
      final api = CityApi.fromJson({});
      expect(api.results, isEmpty);
    });

    test('defaults admin1 to empty string', () {
      final result = Result.fromJson({
        'name': 'Berlin',
        'latitude': 52.52,
        'longitude': 13.405,
      });
      expect(result.admin1, '');
    });

    test('skips malformed and non-finite city matches', () {
      final api = CityApi.fromJson({
        'results': [
          {'name': 'Moscow', 'latitude': 55.75, 'longitude': 37.62},
          {'name': 'Bad', 'latitude': 'x', 'longitude': 1},
          {'name': 'NaN', 'latitude': double.nan, 'longitude': 1},
          'nope',
        ],
      });
      expect(api.results, hasLength(1));
      expect(api.results.single.name, 'Moscow');
    });
  });
}
