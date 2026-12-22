import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/app.dart';
import 'package:rain/core/bootstrap/app_initializer.dart';
import 'package:rain/core/bootstrap/startup_error_app.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/debug_log.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  FlutterError.onError = (details) {
    if (kDebugMode) FlutterError.presentError(details);
    debugLogError('FlutterError', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugLogError('PlatformDispatcher', error, stack);
    return true;
  };

  await _start();
}

Future<void> _start() async {
  try {
    final bootstrap = await AppInitializer.initialize();
    runApp(
      ProviderScope(
        overrides: [bootstrapProvider.overrideWithValue(bootstrap)],
        child: RainApp(bootstrap: bootstrap),
      ),
    );
  } catch (e, st) {
    debugLogError('main', e, st);
    runApp(const StartupErrorApp(onRetry: _start));
  }
}
