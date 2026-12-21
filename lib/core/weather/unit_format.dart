import 'package:rain/domain/entities/app_settings.dart';

/// Display-unit preferences used by [StatusData] and weather widgets.
class UnitFormat {
  const UnitFormat({
    required this.degrees,
    required this.roundDegree,
    required this.timeformat,
    required this.largeElement,
  });

  factory UnitFormat.fromSettings(AppSettings settings) => UnitFormat(
    degrees: settings.degrees,
    roundDegree: settings.roundDegree,
    timeformat: settings.timeformat,
    largeElement: settings.largeElement,
  );

  final String degrees;
  final bool roundDegree;
  final String timeformat;
  final bool largeElement;

  @override
  bool operator ==(Object other) =>
      other is UnitFormat &&
      degrees == other.degrees &&
      roundDegree == other.roundDegree &&
      timeformat == other.timeformat &&
      largeElement == other.largeElement;

  @override
  int get hashCode =>
      Object.hash(degrees, roundDegree, timeformat, largeElement);
}
