import 'package:flutter/material.dart';
import 'shimmer_widget.dart';

class AkunShimmer extends StatelessWidget {
  const AkunShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const ShimmerWidget(
                  width: 80,
                  height: 80,
                  borderRadius: BorderRadius.all(Radius.circular(100)),
                ),
                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      ShimmerWidget(width: 80, height: 18),
                      SizedBox(height: 10),
                      ShimmerWidget(width: 150, height: 22),
                      SizedBox(height: 10),
                      ShimmerWidget(width: double.infinity, height: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const ShimmerWidget(width: double.infinity, height: 100),

          const SizedBox(height: 20),

          const ShimmerWidget(width: double.infinity, height: 50),

          const SizedBox(height: 10),

          const ShimmerWidget(width: double.infinity, height: 50),

          const SizedBox(height: 10),

          const ShimmerWidget(width: double.infinity, height: 50),
        ],
      ),
    );
  }
}
