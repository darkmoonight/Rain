import 'dart:math' as math;

import 'package:rain/core/constants/app_constants.dart';

typedef LibreWxrAlertsBbox = ({
  double west,
  double south,
  double east,
  double north,
});

/// Shrinks oversized viewports; the result never crosses the antimeridian.
LibreWxrAlertsBbox clampLibreWxrAlertsBbox({
  required double west,
  required double south,
  required double east,
  required double north,
  double maxLonSpan = AppConstants.libreWxrAlertsMaxLonSpan,
  double maxLatSpan = AppConstants.libreWxrAlertsMaxLatSpan,
}) {
  var lonSpan = east - west;
  if (lonSpan < 0) lonSpan += 360;
  lonSpan = lonSpan.clamp(0.0, 360.0);

  var s = south.clamp(-90.0, 90.0);
  var n = north.clamp(-90.0, 90.0);
  if (n < s) {
    final tmp = s;
    s = n;
    n = tmp;
  }
  final latSpan = n - s;
  final centerLat = (s + n) / 2;
  final centerLon = _normalizeLon(west + lonSpan / 2);

  final halfLon = math.min(lonSpan, maxLonSpan) / 2;
  final halfLat = math.min(latSpan <= 0 ? maxLatSpan : latSpan, maxLatSpan) / 2;

  s = (centerLat - halfLat).clamp(-90.0, 90.0);
  n = (centerLat + halfLat).clamp(-90.0, 90.0);

  var w = centerLon - halfLon;
  var e = centerLon + halfLon;
  if (w < -180) {
    e += -180 - w;
    w = -180;
  } else if (e > 180) {
    w -= e - 180;
    e = 180;
  }
  w = w.clamp(-180.0, 180.0);
  e = e.clamp(-180.0, 180.0);
  if (e < w) {
    // Fall back to a centered non-crossing strip.
    final span = math.min(maxLonSpan, 2 * halfLon);
    w = (centerLon - span / 2).clamp(-180.0, 180.0 - span);
    e = w + span;
  }

  return (west: w, south: s, east: e, north: n);
}

/// Coarser simplify for large spans.
int libreWxrAlertsSimplifyForBbox(LibreWxrAlertsBbox bbox) {
  final lonSpan = (bbox.east - bbox.west).abs();
  final latSpan = (bbox.north - bbox.south).abs();
  if (lonSpan >= AppConstants.libreWxrAlertsMaxLonSpan * 0.5 ||
      latSpan >= AppConstants.libreWxrAlertsMaxLatSpan * 0.5) {
    return AppConstants.libreWxrAlertsSimplifyLarge;
  }
  return AppConstants.libreWxrAlertsSimplify;
}

double _normalizeLon(double lon) {
  var value = lon;
  while (value < -180) {
    value += 360;
  }
  while (value > 180) {
    value -= 360;
  }
  return value;
}
