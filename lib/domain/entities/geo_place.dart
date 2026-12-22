import 'package:freezed_annotation/freezed_annotation.dart';

part 'geo_place.freezed.dart';

@freezed
abstract class GeoPlace with _$GeoPlace {
  const GeoPlace._();

  const factory GeoPlace({
    double? lat,
    double? lon,
    String? city,
    String? district,
  }) = _GeoPlace;

  String get displayLabel => city ?? district ?? '';
}
