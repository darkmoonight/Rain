import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:rain/domain/entities/entities.dart';

typedef ForecastAlarmContext = ({
  LocationClock clock,
  DateTime wallNow,
  int nowMillis,
});

/// Minimum lead so the plugin accepts alarms that must be in the future.
const forecastNotificationMinimumLeadMillis = 60000;

/// After this grace period past the hour start, a pending alarm is treated as stale.
const forecastNotificationDeliveryGraceMillis = 20 * 60 * 1000;

/// The plugin validates scheduled times against this device clock, not the location clock.
int deviceUtcNowMillis() => DateTime.now().toUtc().millisecondsSinceEpoch;

/// The window may cross midnight; only whole hours are compared.
bool isHourInNotificationWindow(int hour, int startHour, int endHour) {
  if (startHour <= endHour) {
    return hour >= startHour && hour <= endHour;
  }
  return hour >= startHour || hour <= endHour;
}

/// Prefers the API UTC offset over IANA timezone so alarm instants match the forecast.
int forecastScheduleEpochMillis(
  DateTime naive,
  String? timezone, {
  int? utcOffsetSeconds,
}) {
  if (utcOffsetSeconds != null) {
    return DateTime.utc(
          naive.year,
          naive.month,
          naive.day,
          naive.hour,
          naive.minute,
        ).millisecondsSinceEpoch -
        (utcOffsetSeconds * 1000);
  }
  if (timezone != null) {
    try {
      final location = tz.getLocation(timezone);
      return tz.TZDateTime(
        location,
        naive.year,
        naive.month,
        naive.day,
        naive.hour,
        naive.minute,
      ).millisecondsSinceEpoch;
    } catch (e, st) {
      debugLogError('forecastScheduleEpochMillis', e, st);
    }
  }
  return tz.TZDateTime.from(naive, tz.local).millisecondsSinceEpoch;
}

/// Uses the same UTC-epoch basis as [forecastScheduleEpochMillis].
int notificationNowEpochMillis({
  required LocationClock clock,
  required String? timezone,
  required int? utcOffsetSeconds,
  DateTime? wallNow,
}) {
  final wall = wallNow ?? TimeIndexHelper.wallClockNow(clock);
  return forecastScheduleEpochMillis(
    wall,
    timezone,
    utcOffsetSeconds: utcOffsetSeconds,
  );
}

/// Compares UTC epochs on the same basis as zonedSchedule, not naive device DateTime.
bool isForecastNotificationInFuture(
  DateTime naive,
  String? timezone, {
  int? utcOffsetSeconds,
  int? referenceNowMillis,
  LocationClock? clock,
}) {
  final scheduleMillis = forecastScheduleEpochMillis(
    naive,
    timezone,
    utcOffsetSeconds: utcOffsetSeconds,
  );
  final nowMillis =
      referenceNowMillis ??
      notificationNowEpochMillis(
        clock:
            clock ??
            LocationClock(
              timezone: timezone,
              utcOffsetSeconds: utcOffsetSeconds,
            ),
        timezone: timezone,
        utcOffsetSeconds: utcOffsetSeconds,
      );
  return scheduleMillis > nowMillis;
}

ForecastAlarmContext forecastAlarmContext(
  WeatherForecast cache,
  AppSettings settings, {
  DateTime? wallNow,
}) {
  final clock = LocationClock.fromMainWeather(
    cache,
    settingsClockSkewSeconds: settings.clockSkewSeconds,
  );
  final wall = wallNow ?? TimeIndexHelper.wallClockNow(clock);
  return (
    clock: clock,
    wallNow: wall,
    nowMillis: notificationNowEpochMillis(
      clock: clock,
      timezone: cache.timezone,
      utcOffsetSeconds: cache.utcOffsetSeconds,
      wallNow: wall,
    ),
  );
}

int forecastAlarmEpoch(DateTime naive, WeatherForecast cache) =>
    forecastScheduleEpochMillis(
      naive,
      cache.timezone,
      utcOffsetSeconds: cache.utcOffsetSeconds,
    );

/// Uses the later of location and device clocks because the plugin validates against the device clock.
int notificationReferenceNowMillis({
  required int locationNowMillis,
  required int deviceNowMillis,
}) => locationNowMillis > deviceNowMillis ? locationNowMillis : deviceNowMillis;

/// Returns null if the hour already started; near-future hours are bumped by the minimum lead.
int? resolveAlarmEpochMillis({
  required int nowMillis,
  required int deviceNowMillis,
  required int slotEpochMillis,
}) {
  final referenceNow = notificationReferenceNowMillis(
    locationNowMillis: nowMillis,
    deviceNowMillis: deviceNowMillis,
  );
  final minimumSchedule = referenceNow + forecastNotificationMinimumLeadMillis;

  if (slotEpochMillis <= nowMillis) return null;
  if (slotEpochMillis < minimumSchedule) {
    return minimumSchedule;
  }
  return slotEpochMillis;
}

/// Bumps near-future instants to the minimum lead on the device clock, or returns null if already past.
int? alignScheduleEpochForPlugin({
  required int scheduleEpochMillis,
  required int deviceNowMillis,
}) {
  final minimum = deviceNowMillis + forecastNotificationMinimumLeadMillis;
  if (scheduleEpochMillis >= minimum) return scheduleEpochMillis;
  if (scheduleEpochMillis > deviceNowMillis) return minimum;
  return null;
}

bool isForecastNotificationExpired(
  int slotEpochMillis,
  int referenceNowMillis, {
  int graceMillis = forecastNotificationDeliveryGraceMillis,
}) => slotEpochMillis + graceMillis <= referenceNowMillis;

Set<int> expiredForecastNotificationIds({
  required WeatherForecast cache,
  required AppSettings settings,
  required int Function(int scheduleEpochMillis) notificationIdForEpoch,
  int? referenceNowMillis,
}) {
  if (cache.time == null || cache.time!.isEmpty) return {};

  final alarm = forecastAlarmContext(cache, settings);
  final nowMillis = referenceNowMillis ?? alarm.nowMillis;
  final expired = <int>{};

  for (final time in cache.time!) {
    final naive = TimeIndexHelper.parseForecastDateTime(time);
    final epoch = forecastAlarmEpoch(naive, cache);
    if (!isForecastNotificationExpired(epoch, nowMillis)) continue;
    expired.add(notificationIdForEpoch(epoch));
  }

  return expired;
}

/// Falls back to [tz.local] when the IANA id is missing or invalid.
tz.Location notificationTzLocation(String? timezone) {
  if (timezone != null) {
    try {
      return tz.getLocation(timezone);
    } catch (e, st) {
      debugLogError('notificationTzLocation', e, st);
    }
  }
  return tz.local;
}
