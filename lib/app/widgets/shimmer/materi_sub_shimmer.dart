import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class MateriSubShimmer extends StatelessWidget {
  const MateriSubShimmer({super.key});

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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// COVER IMAGE
          shimmerBox(height: 210, width: double.infinity, radius: 12),

          const SizedBox(height: 14),

          /// DESC
          shimmerBox(height: 12, width: double.infinity),

          const SizedBox(height: 8),

          shimmerBox(height: 12, width: double.infinity),

          const SizedBox(height: 8),

          shimmerBox(height: 12, width: 180),

          const SizedBox(height: 24),

          /// TITLE
          shimmerBox(height: 16, width: 150),

          const SizedBox(height: 14),

          /// LIST MATERI
          ...List.generate(
            5,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: shimmerBox(height: 55, width: double.infinity),
            ),
          ),
        ],
      ),
    );
  }
}
