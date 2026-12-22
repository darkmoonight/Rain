import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// The cooldown is shared across isolates because `_rescheduleInFlight` is isolate-local.
///
/// The guard is stamped at the start of cancel+schedule and again when it finishes.
const forecastRescheduleReplenishCooldown = Duration(seconds: 45);

const _guardFileName = 'forecast_reschedule_guard.txt';

typedef GuardFileFactory = Future<File> Function();

GuardFileFactory? _guardFileFactory;
DateTime Function()? _now;

@visibleForTesting
void setForecastRescheduleGuardTestDependencies({
  GuardFileFactory? guardFileFactory,
  DateTime Function()? now,
}) {
  _guardFileFactory = guardFileFactory;
  _now = now;
}

@visibleForTesting
void resetForecastRescheduleGuardTestDependencies() {
  _guardFileFactory = null;
  _now = null;
}

DateTime _currentTime([DateTime? at]) => at ?? (_now?.call() ?? DateTime.now());

/// File content is a single UTC epoch millis string.
Future<File> _guardFile() async {
  if (_guardFileFactory != null) return _guardFileFactory!();
  final dir = await getApplicationSupportDirectory();
  return File('${dir.path}${Platform.pathSeparator}$_guardFileName');
}

Future<void> markForecastRescheduleCompleted([DateTime? at]) async {
  final millis = _currentTime(at).millisecondsSinceEpoch;
  try {
    await (await _guardFile()).writeAsString('$millis');
  } catch (_) {
    // Best-effort.
  }
}

Future<bool> shouldSkipForecastReplenish({
  Duration cooldown = forecastRescheduleReplenishCooldown,
}) async {
  try {
    final file = await _guardFile();
    if (!await file.exists()) return false;
    final raw = await file.readAsString();
    final millis = int.tryParse(raw.trim());
    if (millis == null) return false;
    final elapsed = _currentTime().millisecondsSinceEpoch - millis;
    return elapsed >= 0 && elapsed < cooldown.inMilliseconds;
  } catch (_) {
    return false;
  }
}
