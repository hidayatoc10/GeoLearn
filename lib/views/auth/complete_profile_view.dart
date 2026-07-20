import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:golearn/app/models/chat_model.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/widgets/input_widget.dart';

class CompleteProfileView extends StatefulWidget {
  const CompleteProfileView({super.key});

  @override
  State<CompleteProfileView> createState() => _CompleteProfileViewState();
}

class _CompleteProfileViewState extends State<CompleteProfileView> {
  final formKey = GlobalKey<FormState>();
  String? npsnError;
  final npsnController = TextEditingController();

  bool isLoading = false;

  Future<void> saveProfile() async {
    try {
      setState(() {
        isLoading = true;
        npsnError = null;
      });

      final npsn = npsnController.text.trim();

      final valid = await isValidNpsn(npsn);

      if (!valid) {
        setState(() {
          npsnError = "NPSN tidak ditemukan";
        });

        return;
      }

      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance.collection("users").doc(uid).update({
        "npsn": int.parse(npsn),
      });

      if (!mounted) return;

      ToastService.showToast(
        context,
        backgroundColor: const Color(0xFF0A2A7A),
        message: "Profil berhasil dilengkapi",
      );

      Navigator.pushNamedAndRemoveUntil(context, '/beranda', (route) => false);
    } catch (e) {
      ToastService.showToast(
        context,
        backgroundColor: Colors.red,
        message: "Terjadi kesalahan",
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    npsnController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                left: 28,
                right: 28,
                top: 30,
                bottom: 20,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// LOGO
                    const Center(
                      child: Column(
                        children: [
                          Text(
                            "GeoLearn",
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A2A7A),
                              height: 1,
                            ),
                          ),

                          SizedBox(height: 8),

                          Text(
                            "Belajar Geografi Jadi Lebih Interaktif",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 35),

                    const Text(
                      "Lengkapi Data Sekolah",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A2A7A),
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      "Sebelum melanjutkan, silakan isi NPSN sekolah Anda terlebih dahulu.",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: 13,
                        height: 1.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// NPSN
                    InputWidget(
                      controller: npsnController,
                      hint: "Masukkan NPSN Sekolah",
                      icon: FontAwesomeIcons.schoolCircleCheck,
                      errorText: npsnError,
                      typeKeyboard: TextInputType.number,

                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "NPSN wajib diisi";
                        }

                        if (value.trim().length != 8) {
                          return "NPSN harus 8 digit";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 30),

                    /// BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [Color(0xFFFFE383), Color(0xFFFCCE30)],
                          ),
                        ),

                        child: ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) {
                                    return;
                                  }

                                  await saveProfile();
                                },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            elevation: 0,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),

                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  "Simpan & Lanjutkan",
                                  style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Center(
                      child: Text(
                        "Data sekolah digunakan untuk menentukan akses pembelajaran dan identitas pengguna.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 12,
                          height: 1.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
