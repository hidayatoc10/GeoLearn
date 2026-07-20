import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class VideoDetailShimmer extends StatelessWidget {
  const VideoDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      children: [
        const SizedBox(height: 10),

        Shimmer(
          duration: const Duration(seconds: 2),
          child: Container(
            width: double.infinity,
            height: 220,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),

        const SizedBox(height: 20),

        Shimmer(
          duration: const Duration(seconds: 2),
          child: Container(
            width: double.infinity,
            height: 230,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}
