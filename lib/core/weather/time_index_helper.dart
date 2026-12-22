import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:rain/core/i18n/cached_date_format.dart';
import 'package:rain/core/i18n/locale_format_helper.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:rain/domain/entities/entities.dart';

/// Prefer [utcOffsetSeconds]; [clockSkewSeconds] corrects a wrong device clock.
class LocationClock {
  const LocationClock({
    this.timezone,
    this.utcOffsetSeconds,
    this.clockSkewSeconds = 0,
  });

  final String? timezone;
  final int? utcOffsetSeconds;
  final int clockSkewSeconds;

  /// Falls back to [settingsClockSkewSeconds] when per-fetch skew is missing.
  factory LocationClock.fromCache({
    required String? timezone,
    int? utcOffsetSeconds,
    int? clockSkewSeconds,
    int settingsClockSkewSeconds = 0,
  }) => LocationClock(
    timezone: timezone,
    utcOffsetSeconds: utcOffsetSeconds,
    clockSkewSeconds: clockSkewSeconds ?? settingsClockSkewSeconds,
  );

  factory LocationClock.fromSavedPlace(
    SavedPlace card, {
    int settingsClockSkewSeconds = 0,
  }) => LocationClock.fromCache(
    timezone: card.timezone,
    utcOffsetSeconds: card.utcOffsetSeconds,
    clockSkewSeconds: card.clockSkewSeconds,
    settingsClockSkewSeconds: settingsClockSkewSeconds,
  );

  factory LocationClock.fromMainWeather(
    WeatherForecast cache, {
    int settingsClockSkewSeconds = 0,
  }) => LocationClock.fromCache(
    timezone: cache.timezone,
    utcOffsetSeconds: cache.utcOffsetSeconds,
    clockSkewSeconds: cache.clockSkewSeconds,
    settingsClockSkewSeconds: settingsClockSkewSeconds,
  );
}

class TimeIndexHelper {
  static int getTime(List<String> time, LocationClock clock) {
    if (time.isEmpty) return 0;

    final now = wallClockNow(clock);

    final exact = time.indexWhere((entry) {
      final parts = _parseIsoParts(entry);
      return parts.year == now.year &&
          parts.month == now.month &&
          parts.day == now.day &&
          parts.hour == now.hour;
    });
    if (exact >= 0) return exact;

    // No exact hour: use the latest slot today at or before the current hour.
    var fallback = 0;
    for (var i = 0; i < time.length; i++) {
      final parts = _parseIsoParts(time[i]);
      if (parts.year == now.year &&
          parts.month == now.month &&
          parts.day == now.day &&
          parts.hour <= now.hour) {
        fallback = i;
      }
    }
    return fallback;
  }

  static int getDay(List<DateTime> time, LocationClock clock) {
    if (time.isEmpty) return 0;

    final now = wallClockNow(clock);

    final exact = time.indexWhere(
      (entry) =>
          entry.year == now.year &&
          entry.month == now.month &&
          entry.day == now.day,
    );
    if (exact >= 0) return exact;

    // First day on or after today; otherwise the last day in the series.
    final fallback = time.indexWhere(
      (entry) =>
          entry.year > now.year ||
          (entry.year == now.year && entry.month > now.month) ||
          (entry.year == now.year &&
              entry.month == now.month &&
              entry.day >= now.day),
    );
    if (fallback >= 0) return fallback;

    return time.length - 1;
  }

  static int indexOfCalendarDay(List<DateTime> days, DateTime date) {
    return days.indexWhere(
      (entry) =>
          entry.year == date.year &&
          entry.month == date.month &&
          entry.day == date.day,
    );
  }

  static ({int hour, int day}) currentIndices({
    required List<String> hourly,
    required List<DateTime> daily,
    required LocationClock clock,
  }) => (hour: getTime(hourly, clock), day: getDay(daily, clock));

  static Duration? daylightDuration(String sunrise, String sunset) {
    final rise = _parseLocalSunTime(sunrise);
    final set = _parseLocalSunTime(sunset);
    if (rise == null || set == null || !set.isAfter(rise)) return null;
    final duration = set.difference(rise);
    if (duration > const Duration(hours: 24)) return null;
    return duration;
  }

  /// Parses sun times as UTC so duration ignores the device timezone.
  static DateTime? _parseLocalSunTime(String value) {
    final raw = value.contains('T')
        ? value
        : '2000-01-01T${value.padLeft(5, '0')}';
    return DateTime.tryParse(raw.endsWith('Z') ? raw : '${raw}Z');
  }

  static bool isCurrentTimeSlot({
    required List<String> hourly,
    required List<DateTime> daily,
    required LocationClock clock,
    required int hourIndex,
    required int dayIndex,
  }) {
    final current = currentIndices(hourly: hourly, daily: daily, clock: clock);
    return hourIndex == current.hour && dayIndex == current.day;
  }

  /// Returns a naive location-local [DateTime], never UTC-marked.
  static DateTime wallClockNow(LocationClock clock) {
    final utc = DateTime.now().toUtc().add(
      Duration(seconds: clock.clockSkewSeconds),
    );
    if (clock.utcOffsetSeconds != null) {
      final shifted = utc.add(Duration(seconds: clock.utcOffsetSeconds!));
      return DateTime(
        shifted.year,
        shifted.month,
        shifted.day,
        shifted.hour,
        shifted.minute,
        shifted.second,
      );
    }
    if (clock.timezone != null) {
      final tzNow = tz.TZDateTime.from(utc, tz.getLocation(clock.timezone!));
      return DateTime(
        tzNow.year,
        tzNow.month,
        tzNow.day,
        tzNow.hour,
        tzNow.minute,
        tzNow.second,
      );
    }
    return utc.toLocal();
  }

  static DateTime parseForecastDate(String iso) {
    final parts = _parseIsoParts(iso);
    return DateTime(parts.year, parts.month, parts.day);
  }

  /// Keeps Open-Meteo wall-clock components as a naive location-local [DateTime].
  static DateTime parseForecastDateTime(String iso) {
    final parts = _parseIsoParts(iso);
    return DateTime(
      parts.year,
      parts.month,
      parts.day,
      parts.hour,
      parts.minute,
    );
  }

  static String formatCalendarDate(DateTime date, String languageCode) =>
      LocaleFormatHelper.calendarDate(date, languageCode);

  static String formatUpdatedAt(
    DateTime updatedAt,
    AppSettings settings,
    String languageCode,
  ) {
    final date = DateFormat.yMMMd(languageCode).format(updatedAt);
    final time = formatDateTime(updatedAt, settings, languageCode);
    return '$date, $time';
  }

  static bool isDaytime(String currentTime, String sunrise, String sunset) {
    final current = _minutesOfDay(_timePart(currentTime));
    final rise = _minutesOfDay(_timePart(sunrise));
    final set = _minutesOfDay(_timePart(sunset));
    return current >= rise && current < set;
  }

  /// Live day/night icons should use this minute, not the hourly slot timestamp.
  static String wallClockTimeString(LocationClock clock) {
    final now = wallClockNow(clock);
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }

  static TimeOfDay parseTime(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) {
      return const TimeOfDay(hour: 0, minute: 0);
    }
    final normalized = _timePart(timeStr);
    if (normalized.contains(' ')) {
      final isPM = normalized.endsWith('PM');
      final timeParts = normalized.split(' ')[0].split(':');
      var hour = int.parse(timeParts[0]);
      if (isPM) hour += 12;
      final minute = int.parse(timeParts[1]);
      return TimeOfDay(hour: hour % 24, minute: minute);
    }
    final parts = normalized.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts.length > 1 ? parts[1] : '0'),
    );
  }

  static String timeTo24h(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  static bool is12HourFormat(AppSettings settings) =>
      settings.timeformat == '12';

  static DateFormat appTimeFormat(AppSettings settings, String languageCode) {
    if (is12HourFormat(settings)) {
      return cachedDateFormat('h:mm a', languageCode);
    }
    return cachedDateFormat('HH:mm', languageCode);
  }

  static String formatDateTime(
    DateTime dateTime,
    AppSettings settings,
    String languageCode,
  ) => appTimeFormat(settings, languageCode).format(dateTime);

  static String formatWallClock(
    DateTime wallClock,
    AppSettings settings,
    String languageCode,
  ) => formatDateTime(
    DateTime(2000, 1, 1, wallClock.hour, wallClock.minute),
    settings,
    languageCode,
  );

  static bool isSameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String formatForecastSlotLabel({
    required DateTime notificationTime,
    required DateTime wallNow,
    required AppSettings settings,
    required String languageCode,
  }) {
    final time = formatWallClock(notificationTime, settings, languageCode);
    if (isSameCalendarDay(notificationTime, wallNow)) return time;
    return '${formatCalendarDate(notificationTime, languageCode)} · $time';
  }

  static String formatTime(
    String? timeStr,
    AppSettings settings,
    String languageCode,
  ) {
    final time = parseTime(timeStr);
    final dateTime = DateTime(0, 0, 0, time.hour, time.minute);
    return formatDateTime(dateTime, settings, languageCode);
  }

  static _IsoParts _parseIsoParts(String value) {
    final datePart = value.contains('T') ? value.split('T').first : value;
    final timePart = value.contains('T')
        ? value.split('T').last.split('.').first.split('Z').first
        : '00:00';
    final dateBits = datePart.split('-');
    final timeBits = timePart.split(':');
    return _IsoParts(
      int.parse(dateBits[0]),
      int.parse(dateBits[1]),
      int.parse(dateBits[2]),
      int.parse(timeBits[0]),
      timeBits.length > 1 ? int.parse(timeBits[1]) : 0,
    );
  }

  static String _timePart(String value) {
    if (value.contains('T')) {
      final part = value.split('T').last;
      return part.split('.').first.split('Z').first;
    }
    return value;
  }

  static int _minutesOfDay(String value) {
    final time = parseTime(value);
    return time.hour * 60 + time.minute;
  }
}

class _IsoParts {
  const _IsoParts(
    this.year,
    this.month,
    this.day,
    this.hour, [
    this.minute = 0,
  ]);

  final int year;
  final int month;
  final int day;
  final int hour;
  final int minute;
}
