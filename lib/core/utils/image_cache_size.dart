import 'package:material_ui/material_ui.dart';

/// Image cache size in physical pixels.
int imageCachePixels(BuildContext context, double logicalSize) {
  final pixels = (logicalSize * MediaQuery.devicePixelRatioOf(context)).ceil();
  return pixels < 1 ? 1 : pixels;
}
