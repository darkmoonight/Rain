import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:rain/core/bootstrap/app_bootstrap.dart';
import 'package:rain/data/repositories/settings_repository.dart';
import 'package:rain/domain/repositories/settings_repository.dart';

/// Provides the app bootstrap container; must be overridden at startup.
final bootstrapProvider = Provider<AppBootstrap>((ref) {
  throw UnimplementedError('bootstrapProvider must be overridden');
});

/// Provides the shared [Isar] database from [bootstrapProvider].
final isarProvider = Provider<Isar>((ref) => ref.watch(bootstrapProvider).isar);

/// Provides the settings repository.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => IsarSettingsRepository(ref.watch(isarProvider)),
);
