import 'dart:async';

import '../../helpers/test_bootstrap.dart';
import '../../helpers/widget_test_harness.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/features/settings/application/package_licenses.dart';
import 'package:rain/features/settings/presentation/view/app_license_page.dart';
import 'package:rain/features/settings/presentation/widgets/app_license_page_shimmer.dart';

void main() {
  late TestBootstrapContext ctx;

  setUp(() async {
    ctx = await createTestBootstrap();
  });

  testWidgets('license shimmer stays within form width on tablet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final pending = Completer<List<PackageLicenseInfo>>();
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(const []);
    });

    await pumpRainWidget(
      tester,
      const AppLicensePage(),
      bootstrap: ctx.bootstrap,
      overrides: [
        packageLicensesProvider.overrideWith((ref) => pending.future),
      ],
    );
    await tester.pump();

    expect(find.byType(AppLicensePageShimmer), findsOneWidget);
    final shimmer = tester.getRect(find.byType(AppLicensePageShimmer));
    final maxWidth = ResponsiveUtils.getFormMaxWidth(
      tester.element(find.byType(AppLicensePage)),
    );
    expect(shimmer.width, lessThanOrEqualTo(maxWidth));
    expect(shimmer.center.dx, closeTo(800 / 2, 1));
  });
}
