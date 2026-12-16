import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/weather/status_weather.dart';
import 'package:rain/core/weather/weather_icon_theme.dart';

void main() {
  final statusWeather = StatusWeather();

  group('StatusWeather.getText', () {
    test('returns clear sky for code 0', () {
      expect(statusWeather.getText(0), isNotEmpty);
    });

    test('returns empty string for null code', () {
      expect(statusWeather.getText(null), '');
    });
  });

  group('StatusWeather image paths', () {
    test('returns asset paths for known codes', () {
      expect(
        statusWeather.getImageNowDaily(0),
        contains('assets/weather_icons/'),
      );
      expect(statusWeather.getImage7Day(61), contains('assets/weather_icons/'));
    });

    test('switches day/night icons based on time', () {
      final day = statusWeather.getImageNow(
        0,
        '2026-06-05T12:00',
        '06:00',
        '18:00',
      );
      final night = statusWeather.getImageNow(
        0,
        '2026-06-05T22:00',
        '06:00',
        '18:00',
      );
      expect(day, isNotEmpty);
      expect(night, isNotEmpty);
      expect(day, isNot(equals(night)));
    });

    test('flips day/night at sunrise minute within the same hour', () {
      const sunrise = '09:02';
      const sunset = '18:00';
      final beforeSunrise = statusWeather.getImageNow(
        0,
        '09:00',
        sunrise,
        sunset,
      );
      final afterSunrise = statusWeather.getImageNow(
        0,
        '09:50',
        sunrise,
        sunset,
      );
      expect(beforeSunrise, isNotEmpty);
      expect(afterSunrise, isNotEmpty);
      expect(beforeSunrise, isNot(equals(afterSunrise)));
      expect(afterSunrise, contains('sun'));
      expect(beforeSunrise, contains('moon'));
    });

    test('uses custom asset root when provided', () {
      final themed = StatusWeather(assetRoot: 'assets/weather_icons/minimal/');
      expect(
        themed.getImageNowDaily(0),
        'assets/weather_icons/minimal/sun.png',
      );
    });

    test('forTheme uses resolved settings theme id', () {
      final themed = StatusWeather.forTheme(WeatherIconTheme.classic);
      expect(themed.assetRoot, 'assets/weather_icons/classic/');
    });
  });
}
