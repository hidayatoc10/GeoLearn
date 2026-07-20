import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class BerandaShimmer extends StatelessWidget {
  const BerandaShimmer({super.key});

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

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      children: [
        box(height: 90, radius: 20),

        const SizedBox(height: 20),

        box(height: 140, radius: 20),

        const SizedBox(height: 20),

        box(height: 20, width: 100),

        const SizedBox(height: 18),

        Row(
          children: [
            box(height: 42, width: 120, radius: 30),
            const SizedBox(width: 12),
            box(height: 42, width: 120, radius: 30),
          ],
        ),

        const SizedBox(height: 20),

        box(height: 20, width: 170),

        const SizedBox(height: 20),

        SizedBox(
          height: 340,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 2,
            separatorBuilder: (_, __) => const SizedBox(width: 18),
            itemBuilder: (_, __) {
              return box(width: 260, height: 340, radius: 22);
            },
          ),
        ),

        const SizedBox(height: 20),

        box(height: 20, width: 120),

        const SizedBox(height: 15),

        Row(
          children: [
            Expanded(child: box(height: 170, radius: 20)),
            const SizedBox(width: 14),
            Expanded(child: box(height: 170, radius: 20)),
          ],
        ),

        const SizedBox(height: 20),

        box(height: 20, width: 140),

        const SizedBox(height: 15),

        box(height: 150, radius: 20),
      ],
    );
  }
}
