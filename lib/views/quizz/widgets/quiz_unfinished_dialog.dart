import 'package:flutter/material.dart';

class QuizUnfinishedDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const QuizUnfinishedDialog({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),

      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Text(
              'Konfirmasi Quiz',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A2A7A),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Masih ada soal yang belum diisi soal yang belum Anda selesaikan',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                height: 1.8,
                color: Colors.red,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Apakah kamu ingin menyudahi Quiz ini ?',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: Color(0xFF6B7280),
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Selesaikan Quiz ?',

              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A2A7A),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: onConfirm,

                style: ElevatedButton.styleFrom(
                  elevation: 0,

                  backgroundColor: const Color(0xFFFACC15),
                ),

                child: const Text('Konfirmasi'),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,

              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },

                child: const Text('Kembali'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
