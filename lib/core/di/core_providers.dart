import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:rain/core/bootstrap/app_bootstrap.dart';
import 'package:rain/core/network/rain_dio.dart';
import 'package:rain/core/services/connectivity_service.dart';
import 'package:rain/domain/entities/device_feature_info.dart';
import 'package:rain/data/repositories/location_cache_repository.dart';
import 'package:rain/data/repositories/settings_repository.dart';
import 'package:rain/domain/repositories/location_cache_repository.dart';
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

/// Provides the primary location cache repository.
final locationCacheRepositoryProvider = Provider<LocationCacheRepository>(
  (ref) => IsarLocationCacheRepository(ref.watch(isarProvider)),
);

/// Shared Dio client with Rain HTTP timeouts.
final dioProvider = Provider<Dio>((ref) => createRainDio());

/// Device connectivity service. Call [ConnectivityService.setup] at startup.
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService()..setup();
  ref.onDispose(service.dispose);
  return service;
});

/// Latest online flag derived from [connectivityServiceProvider].
final onlineProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.onlineChanges;
});

/// Device capabilities captured during bootstrap.
final deviceFeatureProvider = Provider<DeviceFeatureInfo>(
  (ref) => ref.watch(bootstrapProvider).device,
);
