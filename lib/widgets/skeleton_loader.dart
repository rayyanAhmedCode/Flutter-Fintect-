import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme.dart';

class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final ShapeBorder shape;

  const SkeletonLoader.rectangular({
    Key? key,
    required this.width,
    required this.height,
    this.borderRadius = 16.0,
  })  : shape = const RoundedRectangleBorder(),
        super(key: key);

  const SkeletonLoader.circular({
    Key? key,
    required this.width,
    required this.height,
  })  : borderRadius = 9999.0,
        shape = const CircleBorder(),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: LuminousTheme.surfaceHigh,
      highlightColor: LuminousTheme.surfaceHighest,
      period: const Duration(milliseconds: 1500),
      child: Container(
        width: width,
        height: height,
        decoration: ShapeDecoration(
          color: LuminousTheme.surfaceMedium,
          shape: shape is CircleBorder
              ? const CircleBorder()
              : RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
        ),
      ),
    );
  }

  // Pre-configured Shimmer for transactions lists
  static Widget listTileShimmer() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 20.0),
      child: Row(
        children: [
          const SkeletonLoader.rectangular(width: 48, height: 48, borderRadius: 12),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoader.rectangular(width: 120, height: 16),
                const SizedBox(height: 8),
                const SkeletonLoader.rectangular(width: 80, height: 12),
              ],
            ),
          ),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SkeletonLoader.rectangular(width: 60, height: 16),
              SizedBox(height: 8),
              SkeletonLoader.rectangular(width: 40, height: 12),
            ],
          ),
        ],
      ),
    );
  }

  // Pre-configured Shimmer for dashboard KPI grid items
  static Widget cardShimmer({double height = 140.0}) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Container(
        height: height,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: LuminousTheme.surfaceLow.withOpacity(0.4),
          borderRadius: BorderRadius.circular(24.0),
          border: LuminousTheme.glassBorder,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const SkeletonLoader.circular(width: 32, height: 32),
                const SizedBox(width: 8),
                const SkeletonLoader.rectangular(width: 60, height: 14),
              ],
            ),
            const SkeletonLoader.rectangular(width: 80, height: 24),
            const SkeletonLoader.rectangular(width: 100, height: 12),
          ],
        ),
      ),
    );
  }
}
