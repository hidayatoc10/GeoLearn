import 'package:flutter/material.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/viewmodels/auth_viewmode.dart';
import 'package:golearn/app/widgets/input_widget.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class LupaPwView extends StatefulWidget {
  const LupaPwView({super.key});

  @override
  State<LupaPwView> createState() => _LupaPwViewState();
}

class _LupaPwViewState extends State<LupaPwView> {
  final emailController = TextEditingController();
  bool isLoading = false;

  /// FORM KEY
  final formKey = GlobalKey<FormState>();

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

            /// FORM
            child: Form(
              key: formKey,

              child: Column(
                spacing: 15,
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

                  const SizedBox(height: 25),

                  /// TITLE
                  const Text(
                    "Lupa Password?",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0A2A7A),
                    ),
                  ),

                  const Text(
                    "Masukkan email yang terdaftar untuk\nmendapatkan link reset password.",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 13,
                      height: 1.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// EMAIL
                  InputWidget(
                    typeKeyboard: TextInputType.emailAddress,
                    controller: emailController,
                    hint: "Email",
                    icon: FontAwesomeIcons.solidEnvelope,

                    /// VALIDATOR EMAIL
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Email wajib diisi";
                      }

                      if (!value.contains("@") || !value.contains(".")) {
                        return "Format email tidak valid";
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 10),

                  /// BUTTON KIRIM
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
                                /// VALIDASI FORM
                                if (!formKey.currentState!.validate()) {
                                  return;
                                }

                                setState(() {
                                  isLoading = true;
                                });

                                final auth = Provider.of<AuthViewModel>(
                                  context,
                                  listen: false,
                                );

                                String? result = await auth.forgotPassword(
                                  email: emailController.text.trim(),
                                );

                                setState(() {
                                  isLoading = false;
                                });

                                if (result == null) {
                                  ToastService.showToast(
                                    // ignore: deprecated_member_use, use_build_context_synchronously
                                    context,
                                    backgroundColor: const Color(0xFF0A2A7A),
                                    message: 'Link reset password dikirim',
                                  );

                                  Navigator.pushReplacementNamed(
                                    // ignore: deprecated_member_use, use_build_context_synchronously
                                    context,
                                    '/login',
                                  );
                                } else {
                                  ToastService.showToast(
                                    // ignore: deprecated_member_use, use_build_context_synchronously
                                    context,
                                    backgroundColor: Colors.red[900]!,
                                    message: 'Email tidak ditemukan',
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
                                "Kirim Link Reset",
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

                  const SizedBox(height: 5),

                  /// KEMBALI LOGIN
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/login');
                      },
                      child: const Text(
                        "Kembali ke Login",
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0A2A7A),
                        ),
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
