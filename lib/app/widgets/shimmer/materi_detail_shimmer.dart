import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class MateriDetailShimmer extends StatelessWidget {
  const MateriDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer(
            duration: const Duration(seconds: 2),
            child: Container(
              width: double.infinity,
              height: 205,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
