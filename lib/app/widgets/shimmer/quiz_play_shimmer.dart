import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class QuizPlayShimmer extends StatelessWidget {
  const QuizPlayShimmer({super.key});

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
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                box(height: 18, width: 120),

                const SizedBox(height: 24),

                box(height: 12, width: double.infinity),

                const SizedBox(height: 10),

                box(height: 12, width: 250),

                const SizedBox(height: 30),

                ...List.generate(
                  4,
                  (_) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: box(height: 55, width: double.infinity),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
