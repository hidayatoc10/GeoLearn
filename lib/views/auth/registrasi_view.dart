import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:golearn/app/models/chat_model.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/viewmodels/auth_viewmode.dart';
import 'package:golearn/app/widgets/input_widget.dart';
import 'package:provider/provider.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  bool isPasswordHidden = true;
  bool isLoadingRegister = false;
  bool isLoadingGoogle = false;
  final formKey = GlobalKey<FormState>();
  bool isConfirmPasswordHidden = true;
  final nameController = TextEditingController();
  final referralController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final npsnController = TextEditingController();
  String? npsnError;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(
              right: 28,
              left: 28,
              bottom: 20,
              top: 30,
            ),
            child: Form(
              key: formKey,
              child: Column(
                spacing: 6,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// LOGO
                  Center(
                    child: Column(
                      spacing: 8,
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
                  SizedBox(height: 15),
                  const Text(
                    "Buat akun baru",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0A2A7A),
                    ),
                  ),

                  const Text(
                    "Isi data di bawah ini untuk membuat\nakun GeoLearn.",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 13,
                      height: 1.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),

                  /// NAMA
                  InputWidget(
                    controller: nameController,
                    hint: "Nama Lengkap",
                    icon: FontAwesomeIcons.solidUser,

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Nama lengkap wajib diisi";
                      }

                      if (value.trim().length < 3) {
                        return "Nama minimal 3 karakter";
                      }

                      return null;
                    },
                  ),
                  InputWidget(
                    controller: npsnController,
                    hint: "NPSN",
                    icon: FontAwesomeIcons.schoolCircleCheck,
                    errorText: npsnError,

                    typeKeyboard: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(8),
                    ],

                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "NPSN wajib diisi";
                      }

                      if (value.length != 8) {
                        return "NPSN harus 8 digit";
                      }

                      return null;
                    },
                  ),

                  /// EMAIL
                  InputWidget(
                    typeKeyboard: TextInputType.emailAddress,
                    controller: emailController,
                    hint: "Email",
                    icon: FontAwesomeIcons.solidEnvelope,

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Email wajib diisi";
                      }

                      final emailRegex = RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      );

                      if (!emailRegex.hasMatch(value.trim())) {
                        return "Format email tidak valid";
                      }

                      return null;
                    },
                  ),

                  /// PASSWORD
                  InputWidget(
                    controller: passwordController,
                    hint: "Password",
                    icon: FontAwesomeIcons.lock,
                    obscureText: isPasswordHidden,

                    onTap: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Password wajib diisi";
                      }

                      if (value.trim().length < 6) {
                        return "Password minimal 6 karakter";
                      }

                      return null;
                    },
                  ),

                  /// KONFIRMASI PASSWORD
                  InputWidget(
                    controller: confirmPasswordController,
                    hint: "Konfirmasi Password",
                    icon: FontAwesomeIcons.lock,
                    obscureText: isConfirmPasswordHidden,

                    onTap: () {
                      setState(() {
                        isConfirmPasswordHidden = !isConfirmPasswordHidden;
                      });
                    },

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Konfirmasi password wajib diisi";
                      }

                      if (value != passwordController.text) {
                        return "Password tidak sama";
                      }

                      return null;
                    },
                  ),
                  InputWidget(
                    controller: referralController,
                    hint: "Kode Referral (Opsional)",
                    icon: FontAwesomeIcons.gift,
                  ),

                  /// BUTTON DAFTAR
                  Consumer<AuthViewModel>(
                    builder: (context, auth, child) {
                      return SizedBox(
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
                            onPressed: isLoadingRegister
                                ? null
                                : () async {
                                    /// VALIDASI FORM
                                    if (!formKey.currentState!.validate()) {
                                      return;
                                    }
                                    setState(() {
                                      npsnError = null;
                                    });

                                    final validNpsn = await isValidNpsn(
                                      npsnController.text.trim(),
                                    );

                                    if (!validNpsn) {
                                      setState(() {
                                        npsnError = "NPSN tidak ditemukan";
                                      });

                                      return;
                                    }
                                    setState(() {
                                      isLoadingRegister = true;
                                    });

                                    String? result = await auth.register(
                                      name: nameController.text.trim(),
                                      email: emailController.text.trim(),
                                      password: passwordController.text.trim(),

                                      npsn: int.parse(
                                        npsnController.text.trim(),
                                      ),

                                      referredBy: referralController.text
                                          .trim(),
                                    );
                                    setState(() {
                                      isLoadingRegister = false;
                                    });

                                    if (result == null) {
                                      ToastService.showToast(
                                        // ignore: deprecated_member_use, use_build_context_synchronously
                                        context,
                                        backgroundColor: const Color(
                                          0xFF0A2A7A,
                                        ),
                                        message: 'Register Berhasil',
                                      );

                                      Navigator.pushNamedAndRemoveUntil(
                                        // ignore: deprecated_member_use, use_build_context_synchronously
                                        context,
                                        '/beranda',
                                        (route) => false,
                                      );
                                    } else {
                                      ToastService.showToast(
                                        // ignore: deprecated_member_use, use_build_context_synchronously
                                        context,
                                        backgroundColor: Colors.red[900]!,
                                        message: result,
                                      );
                                    }
                                  },

                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              elevation: 0,

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),

                            child: isLoadingRegister
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    "Daftar",
                                    style: TextStyle(
                                      fontFamily: "Poppins",
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      );
                    },
                  ),

                  /// ATAU
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          color: const Color(0xFFDADDE5),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          "atau",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontSize: 15,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: const Color(0xFFDADDE5),
                        ),
                      ),
                    ],
                  ),

                  /// GOOGLE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: OutlinedButton(
                      onPressed: isLoadingGoogle
                          ? null
                          : () async {
                              setState(() {
                                isLoadingGoogle = true;
                              });

                              final auth = Provider.of<AuthViewModel>(
                                context,
                                listen: false,
                              );

                              String? result = await auth.signInWithGoogle();

                              setState(() {
                                isLoadingGoogle = false;
                              });

                              if (result == null) {
                                ToastService.showToast(
                                  // ignore: deprecated_member_use, use_build_context_synchronously
                                  context,
                                  backgroundColor: Color(0xFF0A2A7A),
                                  message: "Login Google berhasil",
                                );

                                Navigator.pushNamedAndRemoveUntil(
                                  // ignore: deprecated_member_use, use_build_context_synchronously
                                  context,
                                  '/beranda',
                                  (route) => false,
                                );
                              } else {
                                ToastService.showToast(
                                  // ignore: deprecated_member_use, use_build_context_synchronously
                                  context,
                                  backgroundColor: Colors.red[900]!,
                                  message:
                                      'Email atau password salah, coba lagi',
                                );
                              }
                            },

                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFDADDE5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        backgroundColor: Colors.white,
                      ),

                      child: isLoadingGoogle
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF0A2A7A),
                              ),
                            )
                          : Row(
                              spacing: 8,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  "lib/assets/images/gambar4.png",
                                  width: 24,
                                  height: 24,
                                ),

                                const Text(
                                  "Daftar dengan Google",
                                  style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),

                  SizedBox(height: 10),

                  /// LOGIN
                  Center(
                    child: RichText(
                      text: TextSpan(
                        text: "Sudah punya akun? ",
                        style: const TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                        children: [
                          TextSpan(
                            text: "Masuk sekarang",
                            style: const TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0A2A7A),
                            ),

                            /// CLICK
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.pushNamed(context, '/login');
                              },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
