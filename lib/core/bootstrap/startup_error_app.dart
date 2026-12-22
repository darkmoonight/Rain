import 'package:material_ui/material_ui.dart';
import 'package:rain/i18n/tr.dart';

/// Last-resort screen when startup fails before [RainApp] can run.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_label('error_occurred', 'An error occurred')),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => onRetry(),
                  child: Text(_label('retry', 'Retry')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _label(String key, String fallback) {
    try {
      final translated = key.tr;
      return translated == key ? fallback : translated;
    } catch (_) {
      return fallback;
    }
  }
}
