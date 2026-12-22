import '../../helpers/test_bootstrap.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/di/providers.dart';

void main() {
  group('settings provider updates', () {
    test('settingsProvider.apply persists degrees change', () async {
      final ctx = await createTestBootstrap();
      final container = createTestContainer(bootstrap: ctx.bootstrap);
      addTearDown(container.dispose);

      await container
          .read(settingsProvider.notifier)
          .apply((s) => s.copyWith(degrees: 'fahrenheit'));

      expect(container.read(settingsProvider).degrees, 'fahrenheit');
      final fromDb = await container
          .read(settingsRepositoryProvider)
          .getSettings();
      expect(fromDb.degrees, 'fahrenheit');
    });

    test('settingsProvider.update persists locale', () async {
      final ctx = await createTestBootstrap();
      final container = createTestContainer(bootstrap: ctx.bootstrap);
      addTearDown(container.dispose);

      await container
          .read(settingsProvider.notifier)
          .update(locale: const Locale('de', 'DE'));

      expect(
        container.read(appSettingsProvider).locale,
        const Locale('de', 'DE'),
      );
      expect(container.read(settingsProvider).language, 'de_DE');
    });

    test('settingsProvider.apply persists wind unit changes', () async {
      final ctx = await createTestBootstrap();
      final container = createTestContainer(bootstrap: ctx.bootstrap);
      addTearDown(container.dispose);

      await container
          .read(settingsProvider.notifier)
          .apply((s) => s.copyWith(wind: 'm/s'));

      expect(container.read(settingsProvider).wind, 'm/s');
    });

    test('concurrent apply calls keep both field changes', () async {
      final ctx = await createTestBootstrap();
      final container = createTestContainer(bootstrap: ctx.bootstrap);
      addTearDown(container.dispose);

      final notifier = container.read(settingsProvider.notifier);
      await Future.wait([
        notifier.apply((s) => s.copyWith(degrees: 'fahrenheit')),
        notifier.apply((s) => s.copyWith(wind: 'm/s')),
      ]);

      final settings = container.read(settingsProvider);
      expect(settings.degrees, 'fahrenheit');
      expect(settings.wind, 'm/s');
    });
  });
}
