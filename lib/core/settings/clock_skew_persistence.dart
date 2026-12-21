import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/di/core_providers.dart';
import 'package:rain/core/settings/settings_notifier.dart';

/// Persists HTTP clock skew when it differs from stored settings.
Future<void> persistClockSkew(Ref ref, int skew) async {
  await ref.read(settingsRepositoryProvider).persistClockSkew(skew);
  final current = ref.read(settingsProvider);
  if (current.clockSkewSeconds != skew) {
    ref
        .read(settingsProvider.notifier)
        .replace(current.copyWith(clockSkewSeconds: skew));
  }
}
