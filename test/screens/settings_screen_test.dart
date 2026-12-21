import '../helpers/fake_package_info.dart';
import '../helpers/fake_services.dart';
import '../helpers/fixtures.dart';
import '../helpers/test_bootstrap.dart';
import '../helpers/widget_test_harness.dart';

import 'package:isar_community/isar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/data/models/db.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/features/settings/presentation/view/settings.dart';
import 'package:rain/features/settings/presentation/widgets/settings_section.dart';

void main() {
  late TestBootstrapContext ctx;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    installFakePackageInfo(version: '2.5.0');
  });

  setUp(() async {
    ctx = await createTestBootstrap();
  });

  group('SettingsPage', () {
    testWidgets('renders all settings sections on desktop', (tester) async {
      await pumpRainWidget(
        tester,
        const SettingsPage(),
        bootstrap: ctx.bootstrap,
      );
      await tester.pump();

      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Functions'), findsOneWidget);
      expect(find.byType(SettingsSection), findsNWidgets(7));
    });

    testWidgets('reflects persisted AMOLED theme setting', (tester) async {
      await ctx.patchSettings((s) => s.copyWith(amoledTheme: true));

      await pumpRainWidget(
        tester,
        const SettingsPage(),
        bootstrap: ctx.bootstrap,
      );
      await tester.pump();

      final amoledSwitch = find.descendant(
        of: find.ancestor(
          of: find.text('AMOLED-theme'),
          matching: find.byType(ListTile),
        ),
        matching: find.byType(Switch),
      );

      expect(tester.widget<Switch>(amoledSwitch).value, isTrue);
    });

    testWidgets('shows app version from package info', (tester) async {
      await pumpRainWidget(
        tester,
        const SettingsPage(),
        bootstrap: ctx.bootstrap,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('2.5.0'), findsOneWidget);
    });

    testWidgets('location switch uses location service', (tester) async {
      await pumpRainWidget(
        tester,
        const SettingsPage(),
        bootstrap: ctx.bootstrap,
        overrides: [
          locationServiceProvider.overrideWithValue(
            FakeLocationService(serviceEnabled: true),
          ),
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      final locationSwitch = find.descendant(
        of: find.ancestor(
          of: find.text('Location'),
          matching: find.byType(ListTile),
        ),
        matching: find.byType(Switch),
      );

      final switchWidget = tester.widget<Switch>(locationSwitch);
      switchWidget.onChanged!(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final saved = ctx.isarContext.isar.settings.where().findFirstSync();
      expect(saved?.location, isTrue);
    });

    testWidgets('renders sections on phone width', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const SettingsPage(),
        bootstrap: ctx.bootstrap,
      );
      await tester.pump();

      expect(find.byType(ResponsiveCenter), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.byType(SettingsSection), findsNWidgets(7));
    });

    testWidgets('caps content width on tablet', (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        const SettingsPage(),
        bootstrap: ctx.bootstrap,
      );
      await tester.pump();

      expect(find.byType(ResponsiveCenter), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);

      final section = tester.getSize(find.byType(SettingsSection).first);
      expect(section.width, lessThanOrEqualTo(520));

      final amoledSwitch = find.descendant(
        of: find.ancestor(
          of: find.text('AMOLED-theme'),
          matching: find.byType(ListTile),
        ),
        matching: find.byType(Switch),
      );
      expect(amoledSwitch, findsOneWidget);
    });

    testWidgets(
      'shows default notification interval when stored value is null',
      (tester) async {
        await ctx.patchSettings(
          (s) => s.copyWith(notifications: true, timeRange: null),
        );

        await pumpRainWidget(
          tester,
          const SettingsPage(),
          bootstrap: ctx.bootstrap,
        );
        await tester.pump();

        final frequency = find.text('Frequency (in hours)');
        await tester.ensureVisible(frequency);
        await tester.pump();

        expect(
          find.descendant(
            of: find.ancestor(of: frequency, matching: find.byType(ListTile)),
            matching: find.text('1'),
          ),
          findsOneWidget,
        );
        expect(find.text('null'), findsNothing);
      },
    );

    // Notification weekdays UI: covered by notification_weekdays_test.dart
    // (widget taps hang under flutter test --concurrency>1).

    // Selection dialogs: see test/widgets/settings/selection_dialog_test.dart
    // (integration taps here hang under flutter test --concurrency>1).
  });
}
