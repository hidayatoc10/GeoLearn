import 'package:flutter/material.dart';

class PremiumStatusDialog extends StatelessWidget {
  final String status;

  const PremiumStatusDialog({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    bool isPending = status == 'pending';
    bool isApproved = status == 'approved';
    bool isRejected = status == 'rejected';

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pembayaran',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A2A7A),
                ),
              ),
              const SizedBox(height: 24),

              /// ICON / IMAGE
              CircleAvatar(
                radius: 60,
                backgroundColor: const Color(0xFFE8F0F9),
                child: Image.asset(
                  'lib/assets/images/JamWaktu.png',
                  width: 60,
                  height: 60,
                ),
              ),
              const SizedBox(height: 24),

              Text(
                isPending
                    ? 'Terima kasih !'
                    : isApproved
                    ? 'Pembayaran Berhasil !'
                    : 'Pembayaran Ditolak',
                style: const TextStyle(
                  color: Color(0xFF0A2A7A),
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                isPending
                    ? 'Bukti pembayaran Anda telah dikirim. Tim kami akan memverifikasi pembayaran Anda dan mengaktifkan status premium.'
                    : isApproved
                    ? 'Pembayaran berhasil diverifikasi. Akun Anda sekarang telah menjadi Premium.'
                    : 'Pembayaran Anda tidak dapat diverifikasi. Silakan kirim ulang bukti pembayaran yang valid.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Color(0xFF0A2A7A),
                ),
              ),
              const SizedBox(height: 24),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Status :',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Color(0xFF0A2A7A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isPending
                      ? const Color(0xFFFFF3CD)
                      : isApproved
                      ? const Color(0xFFE8FFF1)
                      : const Color(0xFFFFE8E8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPending
                          ? Icons.access_time
                          : isApproved
                          ? Icons.check_circle
                          : Icons.cancel,
                      size: 18,
                      color: isPending
                          ? const Color(0xFFE69B00)
                          : isApproved
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isPending
                          ? 'Menunggu Verifikasi'
                          : isApproved
                          ? 'Pembayaran Disetujui'
                          : 'Verifikasi Gagal',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: isPending
                            ? const Color(0xFFE69B00)
                            : isApproved
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // INI BAGIAN KHUSUS GAGAL AJA
              if (isRejected) ...[
                const SizedBox(height: 24),
                const Text(
                  'Merasa ada yang salah?',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0A2A7A),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Hubungi Admin',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO: buka email pake url_launcher
                    },
                    icon: Image.asset(
                      'lib/assets/images/email.png',
                      width: 20,
                      height: 20,
                    ),
                    label: const Text('CS@steucleam@gmail.com'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO: buka WA pake url_launcher
                    },
                    icon: Image.asset(
                      'lib/assets/images/wa.png',
                      width: 30,
                      height: 30,
                    ),
                    label: const Text('+62 0824-1231-4921'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD54F),
                    foregroundColor: Colors.black87,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Kembali',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
