import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:golearn/app/services/premium_code_service.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/widgets/shimmer/akun_shimmer.dart';
import 'package:golearn/views/akun/referral_view.dart';
import 'package:golearn/views/premium/premium_status_view.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class AkunView extends StatefulWidget {
  const AkunView({super.key});

  @override
  State<AkunView> createState() => _AkunViewState();

  static Widget _videoCard(
    BuildContext context, {
    required String image,
    required String title,
    required String url,
  }) {
    final size = MediaQuery.of(context).size;

    return InkWell(
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: () async {
        launchUrl(Uri.parse(url));
      },
      child: Container(
        width: size.width * 0.42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: Image.network(
                  image,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _faqItem({required String title, required String answer}) {
    return Theme(
      data: ThemeData().copyWith(
        dividerColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: EdgeInsets.zero,
          collapsedIconColor: const Color(0xFF0A2A7A),
          iconColor: const Color(0xFF0A2A7A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF0A2A7A),
            ),
          ),
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF0A2A7A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                answer,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  height: 1.5,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _helpButton({required IconData icon, required String title}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF0047C7), Color(0xFF033287)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          FaIcon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _socialItem(IconData icon, String title, Color color) {
    return Column(
      children: [
        CircleAvatar(
          radius: 22,
          // ignore: deprecated_member_use
          backgroundColor: color.withOpacity(0.12),
          child: FaIcon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}

class _AkunViewState extends State<AkunView> {
  bool hasShownPremiumDialog = false;
  bool hasCheckedPremium = false;

  void _showKlaimPremiumDialog() {
    final TextEditingController codeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF0047C7), Color(0xFF033287)],
                      ),
                    ),
                    child: const FaIcon(
                      FontAwesomeIcons.crown,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Klaim Premium',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0A2A7A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Masukkan kode referral atau kode voucher premium kamu di bawah ini',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: codeController,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                    decoration: InputDecoration(
                      hintText: 'MASUKKAN KODE',
                      hintStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.black26,
                        letterSpacing: 1,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF0A2A7A)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Batal',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Color(0xFF0A2A7A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0047C7), Color(0xFF033287)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              final code = codeController.text.trim();
                              if (code.isEmpty) return;

                              Navigator.pop(context);
                              final result = await PremiumCodeService.claimCode(
                                code,
                              );

                              if (!context.mounted) return;

                              if (result == 'success') {
                                ToastService.showToast(
                                  context,
                                  backgroundColor: const Color(0xFF033287),
                                  message:
                                      "Selamat menikmati fitur premium! Jangan lupa belajar ya! :)",
                                );
                              } else {
                                ToastService.showToast(
                                  context,
                                  backgroundColor: Colors.red[900]!,
                                  message: result,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Klaim',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ==== METHOD UNTUK MENAMPILKAN BOTTOM SHEET UBAH PROFIL ====
  void _showUbahProfilDialog(
    BuildContext context,
    Map<String, dynamic> userData,
  ) {
    final user = FirebaseAuth.instance.currentUser;

    final TextEditingController nameController = TextEditingController(
      text: userData['name'] ?? '',
    );
    final TextEditingController semesterController = TextEditingController(
      text: userData['semester']?.toString() ?? '',
    );
    final TextEditingController emailController = TextEditingController(
      text: user?.email ?? '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled:
          true, // Agar bottom sheet bisa menyesuaikan tinggi saat keyboard muncul
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(
              context,
            ).viewInsets.bottom, // Menyesuaikan dengan tinggi keyboard
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            // Menggunakan SingleChildScrollView agar isi bisa di-scroll
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle/garis kecil di atas
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const Text(
                    'Ubah Profil',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Name Field
                  _buildCustomTextField(
                    controller: nameController,
                    hintText: 'Nama Lengkap',
                    icon: FontAwesomeIcons.solidUser,
                  ),
                  const SizedBox(height: 16),

                  // Semester Field
                  _buildCustomTextField(
                    controller: semesterController,
                    hintText: 'Semester',
                    icon: FontAwesomeIcons.calendarDay,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  // Email Field (Read Only)
                  _buildCustomTextField(
                    controller: emailController,
                    hintText: 'Email',
                    icon: FontAwesomeIcons.solidEnvelope,
                    readOnly: true,
                  ),
                  const SizedBox(height: 32),

                  // Buttons Row
                  Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF0047C7),
                                Color(0xFF033287),
                              ], // Ubah warna jadi biru gradient
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              try {
                                // Fungsi simpan update ke Firestore
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(user!.uid)
                                    .update({
                                      'name': nameController.text.trim(),
                                      'semester': semesterController.text
                                          .trim(),
                                    });

                                if (!context.mounted) return;
                                Navigator.pop(context);
                                ToastService.showToast(
                                  context,
                                  backgroundColor: const Color(0xFF033287),
                                  message: "Profil berhasil diperbarui!",
                                );
                              } catch (e) {
                                if (!context.mounted) return;
                                ToastService.showToast(
                                  context,
                                  backgroundColor: Colors.red,
                                  message: "Gagal memperbarui profil.",
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors
                                  .transparent, // Transparan agar gradient terlihat
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Simpan',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFFE5E5E5,
                              ), // Warna abu-abu tombol close
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.close,
                                color: Colors.black,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // WIDGET TEXTFIELD CUSTOM UNTUK BOTTOM SHEET
  Widget _buildCustomTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        color: readOnly ? Colors.grey : Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: Color(0xFF9CA3AF),
        ),
        filled: true,
        fillColor: readOnly ? const Color(0xFFF9FAFB) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Icon(icon, color: const Color(0xFF9CA3AF), size: 18),
        ),
        suffixIconConstraints: const BoxConstraints(minWidth: 40),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Color(0xFF0A2A7A), width: 1.5),
        ),
      ),
    );
  }

  final ValueNotifier<bool> showAllFaq = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      Future.microtask(() {
        // ignore: use_build_context_synchronously
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final List<Map<String, String>> faqList = [
      {
        "question": "Bagaimana cara mendapatkan akun premium?",
        "answer":
            "Kamu dapat melakukan upgrade melalui menu Premium dan memilih paket yang tersedia.",
      },
      {
        "question": "Apakah sertifikat dapat diunduh?",
        "answer":
            "Ya, sertifikat dapat diunduh setelah seluruh materi dan quiz selesai dikerjakan.",
      },
      {
        "question": "Bagaimana cara mengerjakan quiz?",
        "answer":
            "Masuk ke materi yang dipilih lalu tekan tombol Quiz di bagian akhir materi.",
      },
      {
        "question": "Apakah video pembelajaran bisa diputar ulang?",
        "answer":
            "Bisa. Seluruh video yang sudah diakses dapat ditonton kembali kapan saja.",
      },
      {
        "question": "Bagaimana jika saya lupa password?",
        "answer":
            "Gunakan fitur Lupa Password pada halaman login untuk mengatur ulang password akun.",
      },
      {
        "question": "Bagaimana cara menghubungi admin?",
        "answer":
            "Kamu dapat menghubungi admin melalui WhatsApp atau Instagram resmi GeoLearn.",
      },
    ];

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        /// LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF6F7FB),
            body: SafeArea(child: AkunShimmer()),
          );
        }
        if (!snapshot.hasData || snapshot.data?.data() == null) {
          return const Scaffold(
            body: Center(child: Text("Data user tidak ditemukan")),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        if (!hasCheckedPremium) {
          hasCheckedPremium = true;

          Future.microtask(() async {
            await checkAutoPremium();
          });
        }
        return Scaffold(
          backgroundColor: const Color(0xFFF6F7FB),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            scrolledUnderElevation: 0,
            title: const Text(
              'Akun Saya',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0A2A7A),
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.05,
                vertical: size.height * 0.02,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(size.width * 0.04),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          // ignore: deprecated_member_use
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// IMAGE
                        Container(
                          width: size.width * 0.22,
                          height: size.width * 0.22,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child: user.photoURL != null
                                ? Image.network(
                                    user.photoURL!,
                                    fit: BoxFit.cover,
                                  )
                                : Image.asset(
                                    'lib/assets/images/Group_5.png',
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),

                        SizedBox(width: size.width * 0.04),

                        /// CONTENT
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// PREMIUM
                              data['isPremium'] == true
                                  ? const Row(
                                      children: [
                                        FaIcon(
                                          FontAwesomeIcons.crown,
                                          color: Color(0xFFFFB800),
                                          size: 13,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'Premium',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFFFB800),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: const Text(
                                        'Free',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ),

                              const SizedBox(height: 6),

                              /// NAME + BUTTON (DISINI EVENT ONTAP DITAMBAHKAN)
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      data['name'] ?? 'User',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0A2A7A),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // MENGGUNAKAN INKWELL UNTUK KLIK UBAH PROFIL
                                  InkWell(
                                    onTap: () =>
                                        _showUbahProfilDialog(context, data),
                                    borderRadius: BorderRadius.circular(30),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.centerLeft,
                                          colors: [
                                            Color(0xFF0047C7),
                                            Color(0xFF033287),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(30),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF0A2A7A)
                                                // ignore: deprecated_member_use
                                                .withOpacity(0.25),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: const Text(
                                        'Ubah Profil',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              /// KELAS + LEVEL
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Kelas ${data['kelas'] ?? '-'} - Semester ${data['semester'] ?? '-'}',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0A2A7A),
                                    ),
                                  ),
                                  const Text(
                                    'level 1',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0A2A7A),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 6),

                              /// PROGRESS
                              ClipRRect(
                                borderRadius: BorderRadius.circular(100),
                                child: LinearProgressIndicator(
                                  value: ((data['totalPoint'] ?? 0) / 100)
                                      .clamp(0.0, 1.0),
                                  minHeight: 8,
                                  backgroundColor: const Color(0xFFE5E7EB),
                                  color: const Color(0xFFF4C430),
                                ),
                              ),

                              const SizedBox(height: 6),

                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  "${data['totalPoint'] ?? 0} / 100 Xp",
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0A2A7A),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              /// DATE
                              Text(
                                data['premiumExpired'] != null
                                    ? 'Berlaku sampai ${DateFormat('dd MMMM yyyy').format((data['premiumExpired'] as Timestamp).toDate())}'
                                    : 'Akun Anda Belum Premium',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 10,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: size.height * 0.03),
                  ReferralCard(
                    referralCode: data['referralCode'],
                    referredBy: data['referredBy'] ?? '',
                  ),

                  /// TITLE
                  SizedBox(height: size.height * 0.03),

                  // TOMBOL KLAIM PREMIUM - HANYA MUNCUL KALAU BELUM PREMIUM
                  if (data['isPremium'] != true) ...[
                    InkWell(
                      onTap: _showKlaimPremiumDialog,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF0047C7), Color(0xFF033287)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0A2A7A).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const FaIcon(
                                FontAwesomeIcons.crown,
                                color: Color(0xFFFFD54F),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Klaim Premium',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Punya kode voucher? Klaim sekarang!',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                  ],

                  /// TITLE
                  const Text(
                    'Cara Pakai Fitur GeoLearn',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),

                  SizedBox(height: size.height * 0.018),

                  /// YOUTUBE
                  SizedBox(
                    height: size.height * 0.18,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        AkunView._videoCard(
                          context,
                          image:
                              'https://img.youtube.com/vi/eow7GpWb7UI/maxresdefault.jpg',
                          title: 'Cara Pakai\nMateri\nPembelajaran',
                          url: 'https://www.youtube.com/watch?v=eow7GpWb7UI',
                        ),
                        SizedBox(width: size.width * 0.03),
                        AkunView._videoCard(
                          context,
                          image:
                              'https://img.youtube.com/vi/eow7GpWb7UI/maxresdefault.jpg',
                          title: 'Bab 2 Atmos\n dan lainnya',
                          url: 'https://www.youtube.com/watch?v=eow7GpWb7UI',
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: size.height * 0.03),

                  /// FAQ
                  const Text(
                    'FAQ (Frequently Asked Questions)',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),

                  SizedBox(height: size.height * 0.015),

                  ValueListenableBuilder<bool>(
                    valueListenable: showAllFaq,
                    builder: (context, expanded, _) {
                      return Column(
                        children: [
                          AnimatedSize(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            child: expanded
                                ? SizedBox(
                                    height: 320,
                                    child: ListView.builder(
                                      itemCount: faqList.length,
                                      itemBuilder: (context, index) {
                                        return AkunView._faqItem(
                                          title: faqList[index]["question"]!,
                                          answer: faqList[index]["answer"]!,
                                        );
                                      },
                                    ),
                                  )
                                : Column(
                                    children: faqList
                                        .take(3)
                                        .map(
                                          (faq) => AkunView._faqItem(
                                            title: faq["question"]!,
                                            answer: faq["answer"]!,
                                          ),
                                        )
                                        .toList(),
                                  ),
                          ),
                          if (faqList.length > 3)
                            InkWell(
                              hoverColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              splashColor: Colors.transparent,
                              onTap: () {
                                showAllFaq.value = !expanded;
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(
                                  expanded ? 'Sembunyikan' : 'Selengkapnya',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFFFC72C),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),

                  SizedBox(height: size.height * 0.02),

                  /// BANTUAN
                  const Text(
                    'Bantuan',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Ada kendala mengena aplikasi GeoLearn?\nKamu bisa tanya melalui:',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),

                  SizedBox(height: size.height * 0.018),

                  Row(
                    children: [
                      Expanded(
                        child: AkunView._helpButton(
                          icon: FontAwesomeIcons.instagram,
                          title: '@geolearn.official',
                        ),
                      ),
                      SizedBox(width: size.width * 0.03),
                      Expanded(
                        child: AkunView._helpButton(
                          icon: FontAwesomeIcons.whatsapp,
                          title: '+62 838-1291-4921',
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: size.height * 0.03),

                  /// SOCIAL
                  const Text(
                    'Tentang Kami',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),

                  SizedBox(height: size.height * 0.02),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      AkunView._socialItem(
                        FontAwesomeIcons.youtube,
                        'Youtube',
                        Colors.red,
                      ),
                      AkunView._socialItem(
                        FontAwesomeIcons.instagram,
                        'Instagram',
                        Colors.pink,
                      ),
                      AkunView._socialItem(
                        FontAwesomeIcons.xTwitter,
                        'Twitter',
                        Colors.black,
                      ),
                      AkunView._socialItem(
                        FontAwesomeIcons.tiktok,
                        'Tiktok',
                        Colors.black,
                      ),
                      AkunView._socialItem(
                        FontAwesomeIcons.facebook,
                        'Facebook',
                        Colors.blue,
                      ),
                    ],
                  ),

                  SizedBox(height: size.height * 0.04),

                  /// LOGOUT
                  InkWell(
                    onTap: () async {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (route) => false,
                      );

                      await FirebaseAuth.instance.signOut();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4A4A),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Text(
                          'Keluar Akun',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: size.height * 0.03),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
