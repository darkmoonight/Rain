import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/theme/app_font.dart';
import 'package:rain/core/theme/theme.dart';
import 'package:rain/core/widgets/shimmer.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  group('MyShimmer', () {
    testWidgets('renders visible placeholder with configured height', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: const Scaffold(body: MyShimmer(height: 120)),
        ),
      );

      final size = tester.getSize(find.byType(MyShimmer));
      expect(size.height, 120);
      expect(find.byType(Shimmer), findsOneWidget);
    });

    testWidgets('uses dark theme-matched gradient on AMOLED scaffold', (
      tester,
    ) async {
      final appTheme = darkTheme(
        oledColor,
        colorSchemeDark,
        false,
        appFont: AppFont.system,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme,
          home: Builder(
            builder: (context) {
              final (base, highlight) = MyShimmer.shimmerGradientColors(
                context,
              );
              expect(base, isNot(equals(highlight)));
              expect(
                highlight.computeLuminance(),
                greaterThan(base.computeLuminance()),
              );
              expect(base.computeLuminance(), lessThan(0.04));
              expect(highlight.computeLuminance(), lessThan(0.08));
              return const Scaffold(body: MyShimmer(height: 80));
            },
          ),
        ),
      );
      await tester.pump();
    });

    testWidgets('uses the theme card color instead of the default card color', (
      tester,
    ) async {
      final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFF006A6A),
        brightness: Brightness.light,
      );
      final appTheme = lightTheme(
        scheme.surface,
        scheme,
        false,
        appFont: AppFont.system,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme,
          home: Builder(
            builder: (context) {
              final cardColor = Theme.of(context).cardTheme.color!;
              final (base, _) = MyShimmer.shimmerGradientColors(context);
              final defaultCardColor = ThemeData.light().cardColor;
              expect(Theme.of(context).cardColor, cardColor);
              expect(cardColor, isNot(defaultCardColor));
              double distance(Color a, Color b) =>
                  (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs();
              expect(
                distance(base, cardColor),
                lessThan(distance(base, defaultCardColor)),
              );
              return const Scaffold(body: MyShimmer(height: 80));
            },
          ),
        ),
      );
      await tester.pump();
    });
  });

  group('MainWeatherLoadingShimmer', () {
    testWidgets('wraps skeleton in a single shimmer', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: const Scaffold(body: MainWeatherLoadingShimmer()),
        ),
      );

      expect(find.byType(Shimmer), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
    });
  });
}
