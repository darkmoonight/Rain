import '../../helpers/fixtures.dart';
import '../../helpers/test_bootstrap.dart';
import '../../helpers/test_helpers.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/i18n/locale_utils.dart';

void main() {
  setUpAll(() async {
    await initTestEnvironment();
  });

  group('appSettingsProvider', () {
    late TestBootstrapContext ctx;

    setUp(() async {
      ctx = await createTestBootstrap(
        settings: onboardedSettings(roundDegree: true),
      );
    });

    tearDown(() async {
      await ctx.dispose();
    });

    test('derives state from settingsProvider', () {
      final container = createTestContainer(bootstrap: ctx.bootstrap);
      addTearDown(container.dispose);

      final state = container.read(appSettingsProvider);
      expect(state.roundDegree, isTrue);
      expect(state.locale.languageCode, 'en');
    });

    test('settings update persists locale and syncs slang', () async {
      final container = createTestContainer(bootstrap: ctx.bootstrap);
      addTearDown(container.dispose);

      await container
          .read(settingsProvider.notifier)
          .update(locale: const Locale('ru', 'RU'));

      final state = container.read(appSettingsProvider);
      expect(state.locale.languageCode, 'ru');
      expect(appLocaleFromFlutterLocale(state.locale).languageCode, 'ru');
      expect(container.read(settingsProvider).language, 'ru_RU');
    });
  });
}
