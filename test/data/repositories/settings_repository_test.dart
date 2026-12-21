import '../../helpers/fixtures.dart';

import '../../helpers/isar_test_helper.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/data/repositories/settings_repository.dart';
import 'package:rain/domain/repositories/settings_repository.dart';

void main() {
  late TestIsarContext ctx;
  late SettingsRepository repository;
  var savedCount = 0;

  setUp(() async {
    ctx = await openTestIsar();
    savedCount = 0;
    repository = IsarSettingsRepository(ctx.isar, onSaved: () => savedCount++);
  });

  tearDown(() async {});

  group('SettingsRepository', () {
    test('getSettings returns defaults when empty', () async {
      final settings = await repository.getSettings();
      expect(settings.onboard, isFalse);
      expect(settings.timeRange, AppConstants.defaultNotificationIntervalHours);
    });

    test('save persists settings and invokes onSaved', () async {
      final settings = DomainMapper.settingsToDomain(onboardedSettings())
          .copyWith(theme: 'dark');

      await repository.save(settings);

      expect(savedCount, 1);
      final loaded = await repository.getSettings();
      expect(loaded.theme, 'dark');
    });

    test('save persists hideWeatherCharts', () async {
      final settings = DomainMapper.settingsToDomain(onboardedSettings())
          .copyWith(hideWeatherCharts: true);

      await repository.save(settings);

      final loaded = await repository.getSettings();
      expect(loaded.hideWeatherCharts, isTrue);
    });

    test(
      'save writes the default notification interval when it is null',
      () async {
        final settings = DomainMapper.settingsToDomain(onboardedSettings())
            .copyWith(timeRange: null);

        await repository.save(settings);

        final stored = ctx.isar.settings.where().findFirstSync();
        expect(
          stored?.timeRange,
          AppConstants.defaultNotificationIntervalHours,
        );
      },
    );

    test('save persists widgetPlaceId', () async {
      final settings = DomainMapper.settingsToDomain(onboardedSettings())
          .copyWith(widgetPlaceId: 42);

      await repository.save(settings);

      final loaded = await repository.getSettings();
      expect(loaded.widgetPlaceId, 42);
    });

    test('getLocationCache returns empty model when absent', () async {
      final location = await repository.getLocationCache();
      expect(location.city, isNull);
    });
  });
}
