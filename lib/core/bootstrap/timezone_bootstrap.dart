import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Timezone load falls back to UTC.
Future<void> initializeAppTimeZone() async {
  tz_data.initializeTimeZones();
  try {
    final timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName.identifier));
  } catch (e, st) {
    debugLogError('initializeAppTimeZone', e, st);
    tz.setLocalLocation(tz.UTC);
  }
}
