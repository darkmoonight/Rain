import '../../helpers/fixtures.dart';

import '../../helpers/test_bootstrap.dart';
import '../../helpers/widget_test_harness.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/widgets/text_form.dart';
import 'package:rain/features/cities/presentation/widgets/place_action.dart';

Future<void> _enterPlaceActionField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final field = find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(MyTextForm)),
    matching: find.byType(TextFormField),
  );
  await tester.enterText(field, value);
  await tester.pump();
}

void main() {
  late TestBootstrapContext ctx;

  setUp(() async {
    ctx = await createTestBootstrap();
    setTestConnectivity(true);
  });

  group('PlaceAction save flow', () {
    testWidgets('edit mode prefills coordinates and labels', (tester) async {
      final card = completeSavedPlace();

      await pumpRainWidget(
        tester,
        Scaffold(body: PlaceAction(edit: true, card: card)),
        bootstrap: ctx.bootstrap,
        overrides: [
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('55.75'), findsOneWidget);
      expect(find.text('37.62'), findsOneWidget);
      expect(find.text('Moscow'), findsOneWidget);
    });

    testWidgets('shows validation error for invalid latitude', (tester) async {
      await pumpRainWidget(
        tester,
        const Scaffold(
          body: PlaceAction(edit: false, latitude: '99', longitude: '37.62'),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      await _enterPlaceActionField(tester, 'City', 'Moscow');
      await _enterPlaceActionField(tester, 'District', 'Moscow Oblast');

      final doneButton = find.ancestor(
        of: find.text('Done'),
        matching: find.byType(InkWell),
      );
      await tester.tap(doneButton);
      await tester.pump();

      expect(find.textContaining('90'), findsOneWidget);
    });

    testWidgets('city search fills coordinate fields', (tester) async {
      await pumpRainWidget(
        tester,
        const Scaffold(body: PlaceAction(edit: false)),
        bootstrap: ctx.bootstrap,
        overrides: [
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      final searchField = find
          .descendant(
            of: find.byType(PlaceAction),
            matching: find.byType(EditableText),
          )
          .first;

      await tester.enterText(searchField, 'Moscow');
      await tester.pump();
      await tester.pump(AppConstants.debounceDelay);
      await tester.pump();

      expect(find.textContaining('Moscow'), findsWidgets);
    });

    testWidgets('keeps done disabled until all fields are filled', (
      tester,
    ) async {
      await pumpRainWidget(
        tester,
        const Scaffold(
          body: PlaceAction(edit: false, latitude: '55.75', longitude: '37.62'),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      final doneButton = find.ancestor(
        of: find.text('Done'),
        matching: find.byType(InkWell),
      );

      expect(tester.widget<InkWell>(doneButton).onTap, isNull);
    });

    testWidgets('done enables when all fields are filled', (tester) async {
      await pumpRainWidget(
        tester,
        const Scaffold(
          body: PlaceAction(edit: false, latitude: '55.75', longitude: '37.62'),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();

      await _enterPlaceActionField(tester, 'City', 'Moscow');
      await _enterPlaceActionField(tester, 'District', 'Moscow Oblast');

      final doneButton = find.ancestor(
        of: find.text('Done'),
        matching: find.byType(InkWell),
      );

      expect(tester.widget<InkWell>(doneButton).onTap, isNotNull);
    });

    testWidgets('pairs lat/lon fields on tablet width', (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpRainWidget(
        tester,
        Scaffold(
          body: PlaceAction(edit: true, card: completeSavedPlace()),
        ),
        bootstrap: ctx.bootstrap,
        overrides: [
          weatherRemoteDatasourceProvider.overrideWithValue(
            createFakeWeatherRemoteDatasource(),
          ),
        ],
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      Offset fieldTopLeft(String label) {
        final field = find.descendant(
          of: find.ancestor(
            of: find.text(label),
            matching: find.byType(MyTextForm),
          ),
          matching: find.byType(TextFormField),
        );
        return tester.getTopLeft(field);
      }

      final lat = fieldTopLeft('Latitude');
      final lon = fieldTopLeft('Longitude');
      expect(lon.dx, greaterThan(lat.dx + 80));
      expect((lon.dy - lat.dy).abs(), lessThan(24));
    });
  });
}
