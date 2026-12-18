import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/db.dart';

import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() async => initTestEnvironment());

  const moscowClock = LocationClock(
    timezone: 'Europe/Moscow',
    utcOffsetSeconds: 10800,
  );

  group('TimeIndexHelper.parseTime', () {
    test('parses 24h and 12h formats', () {
      expect(
        TimeIndexHelper.parseTime('13:35'),
        const TimeOfDay(hour: 13, minute: 35),
      );
      expect(
        TimeIndexHelper.parseTime('1:05 PM'),
        const TimeOfDay(hour: 13, minute: 5),
      );
      expect(
        TimeIndexHelper.parseTime(null),
        const TimeOfDay(hour: 0, minute: 0),
      );
    });
  });

  group('TimeIndexHelper.timeTo24h', () {
    test('formats padded 24h time', () {
      expect(
        TimeIndexHelper.timeTo24h(const TimeOfDay(hour: 9, minute: 5)),
        '09:05',
      );
    });
  });

  group('TimeIndexHelper.parseForecastDateTime', () {
    test('keeps wall-clock components from ISO', () {
      expect(
        TimeIndexHelper.parseForecastDateTime('2026-06-05T13:30'),
        DateTime(2026, 6, 5, 13, 30),
      );
    });

    test('compares correctly with wallClockNow for slot filtering', () {
      const slot = '2026-06-17T15:00';
      final forecastTime = TimeIndexHelper.parseForecastDateTime(slot);
      expect(forecastTime.isUtc, isFalse);

      // Regression: UTC-marked "now" made 15:00 look like the past at 14:40 local.
      final brokenNow = DateTime.utc(2026, 6, 17, 14, 40);
      expect(forecastTime.isAfter(brokenNow), isFalse);

      final fixedNow = DateTime(2026, 6, 17, 14, 40);
      expect(forecastTime.isAfter(fixedNow), isTrue);
    });
  });

  group('TimeIndexHelper.isDaytime', () {
    test('returns true between sunrise and sunset', () {
      expect(
        TimeIndexHelper.isDaytime('2026-06-05T12:00', '06:00', '18:00'),
        isTrue,
      );
      expect(
        TimeIndexHelper.isDaytime('2026-06-05T20:00', '06:00', '18:00'),
        isFalse,
      );
    });

    test('flips at sunrise minute not the hourly slot', () {
      expect(TimeIndexHelper.isDaytime('09:00', '09:02', '18:00'), isFalse);
      expect(TimeIndexHelper.isDaytime('09:50', '09:02', '18:00'), isTrue);
      expect(TimeIndexHelper.isDaytime('09:02', '09:02', '18:00'), isTrue);
    });
  });

  group('TimeIndexHelper.wallClockNow', () {
    test('applies utc offset and clock skew as naive wall clock', () {
      final utc = DateTime.now().toUtc();
      final wall = TimeIndexHelper.wallClockNow(
        const LocationClock(utcOffsetSeconds: 10800, clockSkewSeconds: 3600),
      );
      final expected = utc.add(const Duration(hours: 4));
      expect(wall.isUtc, isFalse);
      expect(wall.hour, expected.hour);
      expect(wall.minute, expected.minute);
    });
  });

  group('TimeIndexHelper.wallClockTimeString', () {
    test('formats wall clock as HH:mm', () {
      final clock = const LocationClock(
        utcOffsetSeconds: 0,
        clockSkewSeconds: 0,
      );
      final wall = TimeIndexHelper.wallClockNow(clock);
      final formatted = TimeIndexHelper.wallClockTimeString(clock);
      expect(
        formatted,
        '${wall.hour.toString().padLeft(2, '0')}:'
        '${wall.minute.toString().padLeft(2, '0')}',
      );
      expect(RegExp(r'^\d{2}:\d{2}$').hasMatch(formatted), isTrue);
    });
  });

  group('TimeIndexHelper.parseCalendarDate', () {
    test('keeps calendar components from API date strings', () {
      final date = TimeIndexHelper.parseCalendarDate('2026-06-10');
      expect(date.year, 2026);
      expect(date.month, 6);
      expect(date.day, 10);
    });
  });

  group('TimeIndexHelper.getTime', () {
    test('returns 0 for empty input', () {
      expect(TimeIndexHelper.getTime([], moscowClock), 0);
    });

    test('finds exact hour match in timezone series', () {
      final now = DateTime.now().toUtc().add(const Duration(hours: 3));
      final hour = now.hour.toString().padLeft(2, '0');
      final iso =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}T$hour:00';
      final index = TimeIndexHelper.getTime([iso], moscowClock);
      expect(index, 0);
    });
  });

  group('TimeIndexHelper.getDay', () {
    test('returns 0 for empty input', () {
      expect(TimeIndexHelper.getDay([], moscowClock), 0);
    });

    test('finds today in daily series', () {
      final wall = TimeIndexHelper.wallClockNow(moscowClock);
      final today = DateTime(wall.year, wall.month, wall.day);
      final index = TimeIndexHelper.getDay([today], moscowClock);
      expect(index, 0);
    });
  });

  group('TimeIndexHelper.parseForecastDate', () {
    test('keeps calendar components from hourly ISO strings', () {
      final date = TimeIndexHelper.parseForecastDate('2026-06-10T14:00');
      expect(date.year, 2026);
      expect(date.month, 6);
      expect(date.day, 10);
    });
  });

  group('TimeIndexHelper.isCurrentTimeSlot', () {
    test('matches current hourly and daily indices', () {
      final wall = TimeIndexHelper.wallClockNow(moscowClock);
      final hour = wall.hour.toString().padLeft(2, '0');
      final hourly = [
        '${wall.year}-${wall.month.toString().padLeft(2, '0')}-${wall.day.toString().padLeft(2, '0')}T$hour:00',
      ];
      final daily = [DateTime(wall.year, wall.month, wall.day)];

      expect(
        TimeIndexHelper.isCurrentTimeSlot(
          hourly: hourly,
          daily: daily,
          clock: moscowClock,
          hourIndex: 0,
          dayIndex: 0,
        ),
        isTrue,
      );
      expect(
        TimeIndexHelper.isCurrentTimeSlot(
          hourly: hourly,
          daily: daily,
          clock: moscowClock,
          hourIndex: 1,
          dayIndex: 0,
        ),
        isFalse,
      );
    });
  });

  group('TimeIndexHelper clock formatting', () {
    test('detects 12h preference from settings', () {
      expect(
        TimeIndexHelper.is12HourFormat(
          DomainMapper.settingsToDomain(Settings()..timeformat = '12'),
        ),
        isTrue,
      );
      expect(
        TimeIndexHelper.is12HourFormat(
          DomainMapper.settingsToDomain(Settings()..timeformat = '24'),
        ),
        isFalse,
      );
    });

    test('formatTime respects 24h settings', () {
      final settings = DomainMapper.settingsToDomain(
        Settings()..timeformat = '24',
      );
      expect(TimeIndexHelper.formatTime('13:35', settings, 'en'), '13:35');
    });

    test('formatUpdatedAt formats date and time', () {
      final settings = DomainMapper.settingsToDomain(
        Settings()..timeformat = '24',
      );
      final formatted = TimeIndexHelper.formatUpdatedAt(
        DateTime(2026, 6, 9, 14, 30),
        settings,
        'en',
      );
      expect(formatted, contains('Jun'));
      expect(formatted, contains('14:30'));
    });
  });

  group('TimeIndexHelper.daylightDuration', () {
    test('computes duration from ISO and HH:mm sun times', () {
      expect(
        TimeIndexHelper.daylightDuration(
          '2024-06-21T04:30',
          '2024-06-21T21:00',
        ),
        const Duration(hours: 16, minutes: 30),
      );
      expect(
        TimeIndexHelper.daylightDuration('06:00', '18:30'),
        const Duration(hours: 12, minutes: 30),
      );
    });

    test('returns null for invalid or inverted times', () {
      expect(TimeIndexHelper.daylightDuration('bad', '18:00'), isNull);
      expect(TimeIndexHelper.daylightDuration('18:00', '06:00'), isNull);
    });
  });
}
