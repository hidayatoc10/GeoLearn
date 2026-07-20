import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class QuizShimmer extends StatelessWidget {
  const QuizShimmer({super.key});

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

  Widget quizCard() {
    return Shimmer(
      duration: const Duration(seconds: 2),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  shimmerBox(height: 16, width: double.infinity),

                  const SizedBox(height: 10),

                  shimmerBox(height: 12, width: 100),
                ],
              ),
            ),

            const SizedBox(width: 10),

            shimmerBox(height: 30, width: 70, radius: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (_, __) => quizCard(),
        ),
      ],
    );
  }
}
