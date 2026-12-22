import 'package:rain/domain/entities/geo_place.dart';

bool hasNonEmptyLocationText(String? value) =>
    value != null && value.trim().isNotEmpty;

bool hasResolvedLocation(GeoPlace location) =>
    location.lat != null &&
    location.lon != null &&
    (hasNonEmptyLocationText(location.city) ||
        hasNonEmptyLocationText(location.district));

String firstNonEmptyLocationLabel(List<String?> values) {
  for (final value in values) {
    final trimmed = value?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
  }
  return '';
}

/// Omits the district when it duplicates the city.
String formatLocationLabel(String? city, String? district) {
  final c = city ?? '';
  final d = district ?? '';
  if (d.isEmpty) return c;
  if (c.isEmpty) return d;
  if (c == d) return c;
  return '$c, $d';
}
