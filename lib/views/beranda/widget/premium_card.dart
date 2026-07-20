import 'package:flutter/material.dart';
import 'package:golearn/views/premium/premium_status_view.dart';
import 'package:golearn/views/premium/premium_view.dart';

class PremiumCard extends StatelessWidget {
  final bool isPremium;
  final String? premiumStatus;

  const PremiumCard({
    super.key,
    required this.isPremium,
    this.premiumStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: isPremium
              ? const [
            Color(0xFFFDCF33),
            Color(0xFFFCA659),
          ]
              : const [
            Color(0xFF0047C7),
            Color(0xFF033287),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isPremium)
                  const Text(
                    'Kamu sudah premium',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  const Text(
                    'Tingkatkan pengalaman belajarmu dengan PREMIUM',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                SizedBox(height: 16),

                Text(
                  'Akses semua materi tanpa batas',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: isPremium ? Colors.white : Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 18),

                if (!isPremium)
                  ElevatedButton(
                    onPressed: () {
                      /// PENDING
                      if (premiumStatus == 'pending') {
                        showDialog(
                          context: context,
                          builder: (_) =>
                          const PremiumStatusDialog(status: 'pending'),
                        );
                        return;
                      }

                      /// SUDAH DISETUJUI
                      if (premiumStatus == 'approved') {
                        showDialog(
                          context: context,
                          builder: (_) =>
                          const PremiumStatusDialog(status: 'approved'),
                        );
                        return;
                      }

                      /// DITOLAK ATAU BELUM PERNAH DAFTAR
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PremiumView(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF8D23A),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Upgrade Sekarang',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Color(0xFF033287),
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          Image.asset(
            isPremium
                ? 'lib/assets/images/Crown.png'
                : 'lib/assets/images/gambar3.png',
            width: 120,
            height: 120,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}