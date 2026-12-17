import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/weather/aqi_helper.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/weather/presentation/widgets/air_quality/air_quality_card.dart';
import 'package:rain/features/weather/presentation/widgets/air_quality/aqi_pollutant_bar.dart';
import 'package:rain/i18n/strings.g.dart';

void main() {
  setUpAll(() => LocaleSettings.setLocaleSync(AppLocale.enUs));

  testWidgets('AirQualityCard renders pollutant rows', (tester) async {
    const card = SavedPlace(
      time: ['2026-06-05T12:00'],
      europeanAqi: [26],
      usAqi: [45],
      pm25: [11],
      pm10: [12],
      ozone: [48],
      no2: [30],
      so2: [4.8],
      co: [170],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: AirQualityCard(
              weatherCard: card,
              hourIndex: 0,
              aqiStandard: AqiHelper.european,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(AqiPollutantBar), findsNothing);

    await tester.tap(find.text('Pollutants'));
    await tester.pumpAndSettle();

    expect(find.byType(AqiPollutantBar), findsNWidgets(6));
  });

  testWidgets('AirQualityCard falls back to nearest hour with AQI', (
    tester,
  ) async {
    const card = SavedPlace(
      time: [
        '2026-06-05T12:00',
        '2026-06-05T13:00',
        '2026-06-05T14:00',
      ],
      europeanAqi: [26, null, null],
      usAqi: [45, null, null],
      pm25: [11, null, null],
      pm10: [12, null, null],
      ozone: [48, null, null],
      no2: [30, null, null],
      so2: [4.8, null, null],
      co: [170, null, null],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: AirQualityCard(
              weatherCard: card,
              hourIndex: 2,
              aqiStandard: AqiHelper.european,
            ),
          ),
        ),
      ),
    );

    expect(find.text('26'), findsOneWidget);
    expect(find.textContaining('Air quality'), findsOneWidget);
  });

  testWidgets('AirQualityCard shrinks when AQI is missing', (tester) async {
    const card = SavedPlace(
      time: ['2026-06-05T12:00'],
      europeanAqi: null,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: AirQualityCard(
              weatherCard: card,
              hourIndex: 0,
              aqiStandard: AqiHelper.european,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('Air quality'), findsNothing);
    expect(find.text('—'), findsNothing);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('AirQualityCard finds distant hour beyond 12h window', (
    tester,
  ) async {
    final europeanAqi = List<double?>.filled(20, null);
    europeanAqi[0] = 26;
    final card = SavedPlace(
      time: List.generate(20, (i) => '2026-06-05T${i.toString().padLeft(2, '0')}:00'),
      europeanAqi: europeanAqi,
      usAqi: List<double?>.filled(20, null),
      pm25: List<double?>.filled(20, null)..[0] = 11,
      pm10: List<double?>.filled(20, null),
      ozone: List<double?>.filled(20, null),
      no2: List<double?>.filled(20, null),
      so2: List<double?>.filled(20, null),
      co: List<double?>.filled(20, null),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: AirQualityCard(
              weatherCard: card,
              hourIndex: 19,
              aqiStandard: AqiHelper.european,
            ),
          ),
        ),
      ),
    );

    expect(find.text('26'), findsOneWidget);
  });
}
