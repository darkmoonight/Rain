import 'dart:io';

import '../../helpers/isar_test_helper.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/mappers/domain_mapper.dart';
import 'package:rain/data/mappers/settings_mapper.dart';
import 'package:rain/data/migrations/widget_appearance_migration.dart';
import 'package:rain/data/models/db.dart';

const _isarNullLong = -9223372036854775808;

void main() {
  late TestIsarContext ctx;

  setUp(() async {
    ctx = await openTestIsar();
  });

  Future<void> persist(Settings settings) async {
    await ctx.isar.writeTxn(() => ctx.isar.settings.put(settings));
  }

  test('replaces Isar null longs with widget appearance defaults', () async {
    final settings = Settings()
      ..widgetBackgroundOpacity = _isarNullLong
      ..widgetPadding = _isarNullLong
      ..widgetFont = '';
    await persist(settings);

    final migrated = await migrateWidgetAppearanceIfNeeded(ctx.isar, settings);

    expect(migrated, isTrue);
    expect(settings.widgetBackgroundOpacity, AppConstants.widgetOpacityDefault);
    expect(settings.widgetPadding, AppConstants.widgetPaddingDefault);
    expect(settings.widgetFont, 'system');

    final stored = ctx.isar.settings.where().findFirstSync();
    expect(stored!.widgetBackgroundOpacity, AppConstants.widgetOpacityDefault);
    expect(stored.widgetPadding, AppConstants.widgetPaddingDefault);
    expect(stored.widgetFont, 'system');

    final domain = DomainMapper.settingsToDomain(settings);
    expect(domain.widgetBackgroundOpacity, AppConstants.widgetOpacityDefault);
    expect(domain.widgetPadding, AppConstants.widgetPaddingDefault);
    expect(domain.widgetFont, 'system');
  });

  test('leaves valid widget appearance values unchanged', () async {
    final settings = Settings()
      ..widgetBackgroundOpacity = 40
      ..widgetPadding = 0
      ..widgetFont = 'serif';
    await persist(settings);

    final migrated = await migrateWidgetAppearanceIfNeeded(ctx.isar, settings);

    expect(migrated, isFalse);
    expect(settings.widgetBackgroundOpacity, 40);
    expect(settings.widgetPadding, 0);
    expect(settings.widgetFont, 'serif');
  });

  test('normalizes out-of-range opacity and padding', () async {
    final settings = Settings()
      ..widgetBackgroundOpacity = 150
      ..widgetPadding = -5
      ..widgetFont = 'serif';
    await persist(settings);

    final migrated = await migrateWidgetAppearanceIfNeeded(ctx.isar, settings);

    expect(migrated, isTrue);
    final stored = ctx.isar.settings.where().findFirstSync();
    expect(stored!.widgetBackgroundOpacity, AppConstants.widgetOpacityDefault);
    expect(stored.widgetPadding, AppConstants.widgetPaddingDefault);
    expect(
      normalizeWidgetBackgroundOpacity(150),
      AppConstants.widgetOpacityDefault,
    );
    expect(normalizeWidgetPadding(-5), AppConstants.widgetPaddingDefault);
  });

  test('resets the legacy padding default once', () async {
    final settings = Settings()..widgetPadding = 12;
    await persist(settings);

    final first = await resetLegacyWidgetPaddingIfNeeded(
      ctx.isar,
      settings,
      ctx.directory.path,
    );
    expect(first, isTrue);
    expect(settings.widgetPadding, AppConstants.widgetPaddingDefault);

    final stored = ctx.isar.settings.where().findFirstSync();
    expect(stored!.widgetPadding, AppConstants.widgetPaddingDefault);
    expect(
      File('${ctx.directory.path}/widget_padding_layout_default').existsSync(),
      isTrue,
    );

    settings.widgetPadding = 12;
    final second = await resetLegacyWidgetPaddingIfNeeded(
      ctx.isar,
      settings,
      ctx.directory.path,
    );
    expect(second, isFalse);
    expect(settings.widgetPadding, 12);
  });
}
