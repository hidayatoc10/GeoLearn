import 'package:flutter/material.dart';

class NoInternetView extends StatelessWidget {
  const NoInternetView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Icon(
              Icons.wifi_off,
              size: 90,
              color: Colors.red,
            ),

            const SizedBox(height: 20),

            const Text(
              'Tidak Ada Internet',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Periksa koneksi internet anda',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),

          ],
        ),
      ),
    );
  }
}