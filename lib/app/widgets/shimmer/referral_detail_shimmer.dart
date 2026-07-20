import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class ReferralDetailShimmer extends StatelessWidget {
  const ReferralDetailShimmer({super.key});

  Widget box({required double height, double? width, double radius = 12}) {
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

  Widget userCard() {
    return Shimmer(
      duration: const Duration(seconds: 2),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  box(height: 14, width: 120),

                  const SizedBox(height: 8),

                  box(height: 10, width: 80),
                ],
              ),
            ),

            box(height: 28, width: 70, radius: 30),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: List.generate(5, (_) => userCard()));
  }
}
