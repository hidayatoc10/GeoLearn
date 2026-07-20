import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class ChatLoadingShimmer extends StatelessWidget {
  const ChatLoadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      itemBuilder: (context, index) {
        final isMe = index % 2 == 0;

        return Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Shimmer(
            color: Colors.grey.shade300,
            direction: ShimmerDirection.fromLBRT(),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              width: MediaQuery.of(context).size.width * (isMe ? .55 : .7),
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        );
      },
    );
  }
}
