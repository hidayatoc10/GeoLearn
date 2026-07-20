import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/viewmodels/auth_viewmode.dart';
import 'package:golearn/app/widgets/input_widget.dart';
import 'package:provider/provider.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  bool isPasswordHidden = true;
  final emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();
  bool isLoadingLogin = false;
  bool isLoadingGoogle = false;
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
                spacing: 13,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// LOGO
                  const Center(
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

                  const SizedBox(height: 20),

                  /// TITLE
                  const Text(
                    "Selamat datang kembali!",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0A2A7A),
                    ),
                  ),

                  const Text(
                    "Masuk untuk melanjutkan\npembelajaran geografi Anda.",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 13,
                      height: 1.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),

                  const SizedBox(height: 10),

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

                  /// LUPA PASSWORD
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/lupaPw');
                      },
                      child: const Text(
                        "Lupa password?",
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0A2A7A),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  /// BUTTON LOGIN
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
                        onPressed: isLoadingLogin
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) {
                                  return;
                                }

                                setState(() {
                                  isLoadingLogin = true;
                                });

                                final auth = Provider.of<AuthViewModel>(
                                  context,
                                  listen: false,
                                );

                                String? result = await auth.login(
                                  email: emailController.text.trim(),
                                  password: passwordController.text.trim(),
                                );

                                setState(() {
                                  isLoadingLogin = false;
                                });

                                if (result == null) {
                                  String role = await auth.getCurrentUserRole();

                                  ToastService.showToast(
                                    context,
                                    backgroundColor: const Color(0xFF0A2A7A),
                                    message: 'Login Berhasil',
                                  );

                                  if (role == "teacher") {
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      '/teacher',
                                      (route) => false,
                                    );
                                  } else {
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      '/beranda',
                                      (route) => false,
                                    );
                                  }
                                } else {
                                  ToastService.showToast(
                                    context,
                                    backgroundColor: Colors.red[900]!,
                                    message:
                                        'Email atau password salah, coba lagi',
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

                        child: isLoadingLogin
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "Masuk",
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
                                String role = await auth.getCurrentUserRole();
                                bool completed = await auth
                                    .isProfileCompleted();

                                if (!completed) {
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    '/completeProfile',
                                    (route) => false,
                                  );

                                  return;
                                }
                                if (role == "teacher") {
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    '/teacher',
                                    (route) => false,
                                  );
                                } else {
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    '/beranda',
                                    (route) => false,
                                  );
                                }
                              } else {
                                ToastService.showToast(
                                  // ignore: deprecated_member_use, use_build_context_synchronously
                                  context,
                                  backgroundColor: Colors.red[900]!,

                                  message: result,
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
                                  "Masuk dengan Google",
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

                  const SizedBox(height: 10),

                  /// REGISTER
                  Center(
                    child: RichText(
                      text: TextSpan(
                        text: "Belum punya akun? ",
                        style: const TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                        children: [
                          TextSpan(
                            text: "Daftar sekarang",
                            style: const TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0A2A7A),
                            ),

                            /// CLICK
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.pushNamed(context, '/register');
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
