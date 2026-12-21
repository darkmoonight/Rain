import 'package:isar_community/isar.dart';
import 'package:rain/core/bootstrap/app_bootstrap.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'isar_test_helper.dart';
import 'fixtures.dart';
import 'widget_test_harness.dart';

/// Result of [createTestBootstrap] with resources to tear down.
class TestBootstrapContext {
  TestBootstrapContext({required this.bootstrap, required this.isarContext});

  AppBootstrap bootstrap;
  final TestIsarContext isarContext;

  /// Updates the domain settings snapshot and the persisted Isar row.
  Future<void> patchSettings(
    AppSettings Function(AppSettings settings) patch,
  ) async {
    final next = patch(bootstrap.settings);
    bootstrap = bootstrap.copyWith(settings: next);
    // Sync Isar APIs keep widget tests from stalling under FakeAsync.
    final existing = isarContext.isar.settings.where().findFirstSync();
    isarContext.isar.writeTxnSync(() {
      isarContext.isar.settings.putSync(
        DomainMapper.settingsToIsar(next, existing: existing),
      );
    });
  }

  Future<void> dispose() async {
    // Shared Isar is closed in flutter_test_config.dart.
  }
}

/// Creates an [AppBootstrap] backed by a temporary Isar database.
Future<TestBootstrapContext> createTestBootstrap({
  Settings? settings,
  GeoPlace? locationCache,
}) async {
  final isarContext = await openTestIsar();
  final settingsObj = settings ?? onboardedSettings();
  await seedSettings(isarContext.isar, settingsObj);

  final location = locationCache ?? sampleGeoPlace();
  await isarContext.isar.writeTxn(
    () =>
        isarContext.isar.locationCaches.put(DomainMapper.placeToIsar(location)),
  );
  return TestBootstrapContext(
    bootstrap: AppBootstrap(
      isar: isarContext.isar,
      settings: DomainMapper.settingsToDomain(settingsObj),
      locationCache: location,
    ),
    isarContext: isarContext,
  );
}

/// Creates a [ProviderContainer] with bootstrap and optional overrides.
ProviderContainer createTestContainer({
  required AppBootstrap bootstrap,
  List overrides = const [],
}) {
  return ProviderContainer(
    overrides: [
      bootstrapProvider.overrideWithValue(bootstrap),
      connectivityServiceProvider.overrideWithValue(TestConnectivityService()),
      ...overrides,
    ],
  );
}
