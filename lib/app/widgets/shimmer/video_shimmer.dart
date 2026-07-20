import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class VideoShimmer extends StatelessWidget {
  const VideoShimmer({super.key});

  Widget shimmerBox({
    required double height,
    double? width,
    double radius = 12,
  }) {
    return Shimmer(
      duration: const Duration(seconds: 2),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  Widget videoCard() {
    return Shimmer(
      duration: const Duration(seconds: 2),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Container(
              width: 110,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  shimmerBox(height: 14, width: double.infinity),

                  const SizedBox(height: 8),

                  shimmerBox(height: 14, width: 150),

                  const SizedBox(height: 12),

                  shimmerBox(height: 10, width: 90),

                  const SizedBox(height: 14),

                  shimmerBox(height: 8, width: double.infinity),

                  const SizedBox(height: 12),

                  shimmerBox(height: 10, width: 60),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 18),

        Expanded(
          child: ListView.separated(
            itemCount: 6,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, __) => videoCard(),
          ),
        ),
      ],
    );
  }
}
