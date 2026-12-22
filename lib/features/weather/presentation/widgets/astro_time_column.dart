import 'package:material_ui/material_ui.dart';
import 'package:rain/core/utils/image_cache_size.dart';

class AstroTimeColumn extends StatelessWidget {
  const AstroTimeColumn({
    super.key,
    required this.label,
    required this.time,
    required this.imagePath,
    required this.labelStyle,
    required this.timeStyle,
  });

  static const double iconSize = 512 / 10;
  static const double _iconGap = 5;

  final String label;
  final String time;
  final String imagePath;
  final TextStyle? labelStyle;
  final TextStyle? timeStyle;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: _iconGap,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  label,
                  style: labelStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(time, style: timeStyle),
              ],
            ),
          ),
          Flexible(
            child: Image.asset(
              imagePath,
              width: AstroTimeColumn.iconSize,
              height: AstroTimeColumn.iconSize,
              cacheWidth: imageCachePixels(context, AstroTimeColumn.iconSize),
              cacheHeight: imageCachePixels(context, AstroTimeColumn.iconSize),
            ),
          ),
        ],
      ),
    );
  }
}
