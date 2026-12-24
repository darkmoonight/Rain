import '../../helpers/fake_home_widget.dart';
import '../../helpers/test_bootstrap.dart';
import '../../helpers/widget_test_harness.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rain/core/services/background_refresh_log.dart';
import 'package:rain/features/settings/presentation/view/widget_settings_page.dart';
import 'package:rain/features/settings/presentation/widgets/settings_tile.dart';
import 'package:rain/i18n/tr.dart';

void main() {
  late TestBootstrapContext ctx;

  setUp(() async {
    installFakeHomeWidget();
    ctx = await createTestBootstrap();
    await recordBackgroundRefreshResult(
      success: false,
      error: 'network timeout',
    );
  });

  tearDown(() async {
    await ctx.dispose();
  });

  testWidgets('WidgetSettingsPage shows background refresh diagnostics', (
    tester,
  ) async {
    await pumpRainWidget(
      tester,
      const WidgetSettingsPage(),
      bootstrap: ctx.bootstrap,
    );

    await tester.pumpAndSettle();

    expect(find.text('lastBackgroundRefresh'.tr), findsOneWidget);
    expect(find.text('backgroundRefreshError'.tr), findsOneWidget);
    expect(find.text('network timeout'), findsOneWidget);

    expect(find.text('data'.tr), findsOneWidget);
    expect(find.text('widgetCity'.tr), findsOneWidget);
    expect(find.text('widgetAdd'.tr), findsOneWidget);
    expect(find.text('widgetMaterialYouCompact'.tr), findsOneWidget);
    expect(find.text('widgetUpdates'.tr), findsOneWidget);
    expect(find.text('reloadWidget'.tr), findsOneWidget);
    expect(find.text('appearance'.tr), findsOneWidget);
    expect(find.text('widgetFont'.tr), findsOneWidget);

    await tester.scrollUntilVisible(find.text('light'.tr), 300);
    expect(find.text('light'.tr), findsOneWidget);
    await tester.scrollUntilVisible(find.text('dark'.tr), 300);
    expect(find.text('dark'.tr), findsOneWidget);
    await tester.scrollUntilVisible(find.text('resetAllWidgetColors'.tr), 300);
    expect(find.text('resetColor'.tr), findsOneWidget);
    expect(find.text('resetAllWidgetColors'.tr), findsOneWidget);
  });

  testWidgets('appearance icons match their labels', (tester) async {
    await pumpRainWidget(
      tester,
      const WidgetSettingsPage(),
      bootstrap: ctx.bootstrap,
    );
    await tester.pumpAndSettle();

    final fontTitle = tester.widget<Text>(find.text('widgetFont'.tr));
    final fontIcon = find.descendant(
      of: find.ancestor(
        of: find.text('widgetFont'.tr),
        matching: find.byType(SettingsTile),
      ),
      matching: find.byIcon(IconsaxPlusLinear.text),
    );
    expect(
      IconTheme.of(tester.element(fontIcon)).color,
      fontTitle.style?.color,
    );

    final opacityTitle = tester.widget<Text>(
      find.text('widgetBackgroundOpacity'.tr),
    );
    final opacityIcon = tester.widget<Icon>(
      find.byIcon(IconsaxPlusLinear.blend),
    );
    expect(opacityIcon.color, opacityTitle.style?.color);
  });
}
