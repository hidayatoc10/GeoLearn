import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HeaderSection extends StatelessWidget {
  final String name;
  final User user = FirebaseAuth.instance.currentUser!;

  HeaderSection({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $name! 👋',

                maxLines: 1,
                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Selamat belajar geografi hari ini',

                maxLines: 1,
                overflow: TextOverflow.ellipsis,

                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),

          child: user.photoURL != null
              ? Image.network(
                  user.photoURL!,
                  fit: BoxFit.cover,
                  width: 50,
                  height: 50,
                )
              : Image.asset(
                  'lib/assets/images/Group_5.png',
                  fit: BoxFit.cover,
                  width: 50,
                  height: 50,
                ),
        ),
      ],
    );
  }
}
