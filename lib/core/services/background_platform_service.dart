import 'dart:io';

import 'package:flutter/services.dart';

const _channel = MethodChannel('com.yoshi.rain/background');

Future<bool> openBatterySettings() async {
  if (!Platform.isAndroid) return false;
  try {
    final result = await _channel.invokeMethod<bool>('openBatterySettings');
    return result ?? false;
  } on PlatformException {
    return false;
  }
}

Future<List<dynamic>?> fetchSystemFonts() async {
  if (!Platform.isAndroid) return null;
  return _channel.invokeMethod<List<dynamic>>('systemFonts');
}
