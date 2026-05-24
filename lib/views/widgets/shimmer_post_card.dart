import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';

/// Skeleton loading placeholder for a PostCard.
class ShimmerPostCard extends StatelessWidget {
  const ShimmerPostCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.divider, width: 0.5),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar skeleton
            const _Box(width: 44, height: 44, radius: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Author row
                  Row(
                    children: [
                      const _Box(width: 100, height: 12, radius: 6),
                      const SizedBox(width: 8),
                      const _Box(width: 60, height: 12, radius: 6),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Title
                  const _Box(width: double.infinity, height: 14, radius: 6),
                  const SizedBox(height: 6),
                  const _Box(width: 200, height: 14, radius: 6),
                  const SizedBox(height: 10),
                  // Body
                  const _Box(width: double.infinity, height: 12, radius: 6),
                  const SizedBox(height: 4),
                  const _Box(width: double.infinity, height: 12, radius: 6),
                  const SizedBox(height: 4),
                  const _Box(width: 150, height: 12, radius: 6),
                  const SizedBox(height: 14),
                  // Action bar
                  Row(
                    children: const [
                      _Box(width: 40, height: 12, radius: 6),
                      SizedBox(width: 20),
                      _Box(width: 40, height: 12, radius: 6),
                      SizedBox(width: 20),
                      _Box(width: 40, height: 12, radius: 6),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A colored rounded rectangle placeholder block.
class _Box extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _Box({
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.shimmerBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A list of shimmer cards for initial loading state.
class ShimmerFeedList extends StatelessWidget {
  final int count;
  const ShimmerFeedList({super.key, this.count = 6});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      itemBuilder: (context, index) => const ShimmerPostCard(),
    );
  }
}
