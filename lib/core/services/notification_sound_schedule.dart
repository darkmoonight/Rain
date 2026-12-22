import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Survives cold starts so ensure can reschedule when sound or channel disagrees with pending alarms.
///
/// File format is `0`/`1` or `0|channelId`/`1|channelId`, with bare flags as legacy.
const _soundScheduleFileName = 'forecast_sound_schedule.txt';

class ScheduledNotificationSoundState {
  const ScheduledNotificationSoundState({
    required this.withSound,
    this.channelId,
  });

  final bool withSound;

  /// Sound channel used when [withSound] was true; null for silent or legacy rows.
  final String? channelId;
}

typedef SoundScheduleFileFactory = Future<File> Function();

SoundScheduleFileFactory? _soundScheduleFileFactory;

@visibleForTesting
void setNotificationSoundScheduleTestDependencies({
  SoundScheduleFileFactory? fileFactory,
}) {
  _soundScheduleFileFactory = fileFactory;
}

@visibleForTesting
void resetNotificationSoundScheduleTestDependencies() {
  _soundScheduleFileFactory = null;
}

Future<File> _soundScheduleFile() async {
  if (_soundScheduleFileFactory != null) return _soundScheduleFileFactory!();
  final dir = await getApplicationSupportDirectory();
  return File('${dir.path}${Platform.pathSeparator}$_soundScheduleFileName');
}

@visibleForTesting
ScheduledNotificationSoundState? parseScheduledNotificationSound(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  final parts = trimmed.split('|');
  final flag = parts[0];
  final bool withSound;
  if (flag == '1') {
    withSound = true;
  } else if (flag == '0') {
    withSound = false;
  } else {
    return null;
  }

  String? channelId;
  if (parts.length > 1) {
    final id = parts.sublist(1).join('|').trim();
    if (id.isNotEmpty) channelId = id;
  }
  return ScheduledNotificationSoundState(
    withSound: withSound,
    channelId: channelId,
  );
}

Future<ScheduledNotificationSoundState?>
readScheduledNotificationSoundState() async {
  try {
    final file = await _soundScheduleFile();
    if (!await file.exists()) return null;
    return parseScheduledNotificationSound(await file.readAsString());
  } catch (_) {
    return null;
  }
}

Future<bool?> readScheduledNotificationSound() async {
  return (await readScheduledNotificationSoundState())?.withSound;
}

Future<void> writeScheduledNotificationSound(
  bool withSound, {
  String? channelId,
}) async {
  try {
    final flag = withSound ? '1' : '0';
    final value = (channelId != null && channelId.isNotEmpty)
        ? '$flag|$channelId'
        : flag;
    await (await _soundScheduleFile()).writeAsString(value);
  } catch (_) {
    // Best-effort.
  }
}

Future<void> clearScheduledNotificationSound() async {
  try {
    final file = await _soundScheduleFile();
    if (await file.exists()) await file.delete();
  } catch (_) {
    // Best-effort.
  }
}
