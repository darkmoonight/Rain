import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/widgets/shimmer.dart';
import 'package:rain/core/widgets/shimmer_bone.dart';

/// Skeleton placeholder matching [PlaceCard] layout while city cards load.
class PlaceCardShimmer extends StatelessWidget {
  const PlaceCardShimmer({super.key, this.margin});

  /// Defaults to responsive horizontal card margin (phone list).
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final bone = ShimmerBone.placeholderColor(context);
    final resolvedMargin =
        margin ??
        EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.getResponsiveCardMargin(context),
          vertical: 8,
        );

    return MyShimmer.wrap(
      context,
      Card(
        margin: resolvedMargin,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ShimmerBone(width: 52, height: 22, color: bone),
                        const Gap(7),
                        ShimmerBone(width: 88, height: 18, color: bone),
                      ],
                    ),
                    const Gap(10),
                    ShimmerBone(width: 148, height: 18, color: bone),
                    const Gap(5),
                    ShimmerBone(width: 112, height: 16, color: bone),
                  ],
                ),
              ),
              ShimmerBone(width: 56, height: 56, color: bone, borderRadius: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Scrollable skeleton matching [PlaceCardList] column count while cities load.
class PlaceCardsLoadingView extends StatelessWidget {
  const PlaceCardsLoadingView({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) {
    final columns = ResponsiveUtils.getGridCrossAxisCount(context);
    if (columns == 1) {
      return ListView.builder(
        padding: const EdgeInsets.only(top: 4),
        itemCount: count,
        itemBuilder: (_, _) => const PlaceCardShimmer(),
      );
    }

    final inset = ResponsiveUtils.getResponsivePadding(context);
    final rowCount = (count / columns).ceil();
    const gridGap = 12.0;
    const gridCardMargin = EdgeInsets.symmetric(vertical: 8);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(inset, 4, inset, 0),
      itemCount: rowCount,
      itemBuilder: (_, rowIndex) {
        final start = rowIndex * columns;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var col = 0; col < columns; col++) ...[
              if (col > 0) const SizedBox(width: gridGap),
              Expanded(
                child: start + col < count
                    ? const PlaceCardShimmer(margin: gridCardMargin)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        );
      },
    );
  }
}
