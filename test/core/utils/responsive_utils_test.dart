import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/utils/responsive_utils.dart';

void main() {
  Future<void> setViewport(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('ResponsiveUtils breakpoints', () {
    testWidgets('detects mobile, tablet, and desktop widths', (tester) async {
      await setViewport(tester, 400);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.isMobile(context), isTrue);
              expect(ResponsiveUtils.isTablet(context), isFalse);
              expect(ResponsiveUtils.isDesktop(context), isFalse);
              return const SizedBox();
            },
          ),
        ),
      );

      await setViewport(tester, 800);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.isTablet(context), isTrue);
              expect(
                ResponsiveUtils.getMaxContentWidth(context),
                ResponsiveUtils.tabletMaxContentWidth,
              );
              return const SizedBox();
            },
          ),
        ),
      );

      await setViewport(tester, 1200);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.isDesktop(context), isTrue);
              expect(
                ResponsiveUtils.getMaxContentWidth(context),
                ResponsiveUtils.desktopMaxContentWidth,
              );
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('preferWeatherSplit and daily preview counts', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.preferWeatherSplit(context), isFalse);
              expect(ResponsiveUtils.preferNavigationRail(context), isFalse);
              expect(ResponsiveUtils.weatherDailyPreviewCount(context), 5);
              expect(ResponsiveUtils.getWeatherPagePadding(context), 16);
              return const SizedBox();
            },
          ),
        ),
      );

      tester.view.physicalSize = const Size(768, 1024);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.preferWeatherSplit(context), isTrue);
              expect(ResponsiveUtils.preferNavigationRail(context), isTrue);
              expect(ResponsiveUtils.weatherDailyPreviewCount(context), 7);
              expect(ResponsiveUtils.getWeatherPagePadding(context), 16);
              return const SizedBox();
            },
          ),
        ),
      );

      tester.view.physicalSize = const Size(1024, 768);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.preferWeatherSplit(context), isTrue);
              expect(ResponsiveUtils.weatherDailyPreviewCount(context), 7);
              expect(ResponsiveUtils.getWeatherPagePadding(context), 24);
              expect(
                ResponsiveUtils.weatherVariablesCrossAxisCount(500),
                4,
              );
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('preferCompactNow for landscape and short height', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.preferCompactNow(context), isTrue);
              return const SizedBox();
            },
          ),
        ),
      );

      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.preferCompactNow(context), isFalse);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('preferGeolocationSidebar by width', (tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.preferGeolocationSidebar(context), isTrue);
              return const SizedBox();
            },
          ),
        ),
      );

      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(
                ResponsiveUtils.preferGeolocationSidebar(context),
                isFalse,
              );
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('preferLandscapeSplit and form max width', (tester) async {
      tester.view.physicalSize = const Size(900, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.preferLandscapeSplit(context), isTrue);
              expect(
                ResponsiveUtils.getFormMaxWidth(context),
                ResponsiveUtils.tabletMaxContentWidth,
              );
              expect(
                ResponsiveUtils.getOnboardingMaxWidth(context),
                ResponsiveUtils.tabletMaxContentWidth,
              );
              return const SizedBox();
            },
          ),
        ),
      );

      tester.view.physicalSize = const Size(800, 1000);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.preferLandscapeSplit(context), isFalse);
              expect(ResponsiveUtils.getFormMaxWidth(context), 520);
              return const SizedBox();
            },
          ),
        ),
      );

      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.preferLandscapeSplit(context), isFalse);
              expect(ResponsiveUtils.getFormMaxWidth(context), double.infinity);
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('ResponsiveUtils sizing', () {
    testWidgets('scales padding and grid columns by width', (tester) async {
      await setViewport(tester, 400);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.getResponsivePadding(context), 10);
              expect(ResponsiveUtils.getGridCrossAxisCount(context), 1);
              return const SizedBox();
            },
          ),
        ),
      );

      await setViewport(tester, 800);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.getResponsivePadding(context), 16);
              expect(ResponsiveUtils.getGridCrossAxisCount(context), 2);
              return const SizedBox();
            },
          ),
        ),
      );

      await setViewport(tester, 1200);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.getResponsivePadding(context), 24);
              expect(ResponsiveUtils.getGridCrossAxisCount(context), 3);
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('ResponsiveLayout', () {
    testWidgets('selects child by width', (tester) async {
      await setViewport(tester, 400);
      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveLayout(
            mobile: Text('mobile'),
            tablet: Text('tablet'),
            desktop: Text('desktop'),
          ),
        ),
      );
      expect(find.text('mobile'), findsOneWidget);

      await setViewport(tester, 800);
      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveLayout(
            mobile: Text('mobile'),
            tablet: Text('tablet'),
            desktop: Text('desktop'),
          ),
        ),
      );
      expect(find.text('tablet'), findsOneWidget);

      await setViewport(tester, 1200);
      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveLayout(
            mobile: Text('mobile'),
            tablet: Text('tablet'),
            desktop: Text('desktop'),
          ),
        ),
      );
      expect(find.text('desktop'), findsOneWidget);
    });
  });

  group('ResponsiveCenter', () {
    testWidgets('centers child on tablet and desktop widths', (tester) async {
      await setViewport(tester, 800);
      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveCenter(child: SizedBox(width: 100, height: 50)),
        ),
      );
      expect(find.byType(Center), findsOneWidget);

      await setViewport(tester, 1200);
      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveCenter(child: SizedBox(width: 100, height: 50)),
        ),
      );
      expect(find.byType(ResponsiveCenter), findsOneWidget);
      expect(find.byType(Center), findsOneWidget);

      await setViewport(tester, 400);
      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveCenter(child: SizedBox(width: 100, height: 50)),
        ),
      );
      // Narrow phones: no Center wrapper.
      expect(find.byType(Center), findsNothing);
    });

    testWidgets('honors explicit maxWidth on narrow screens', (tester) async {
      await setViewport(tester, 400);
      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveCenter(
            maxWidth: 320,
            child: SizedBox(width: 100, height: 50),
          ),
        ),
      );
      expect(find.byType(Center), findsOneWidget);
      final constrained = find.descendant(
        of: find.byType(ResponsiveCenter),
        matching: find.byType(ConstrainedBox),
      );
      expect(
        tester.widget<ConstrainedBox>(constrained).constraints.maxWidth,
        320,
      );
    });
  });
}
