// ignore_for_file: file_names
import 'package:flutter/material.dart';
import 'package:golearn/app/viewmodels/auth_viewmode.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class LoadingView extends StatefulWidget {
  const LoadingView({super.key});

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    animation = Tween<double>(
      begin: 0.92,
      end: 1,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));

    checkLogin();
  }

  Future<void> checkLogin() async {
    await Future.delayed(const Duration(seconds: 3));

    final authVM = AuthViewModel();

    final status = await authVM.getUserStatus();

    if (!mounted) return;

    if (!status["isLoggedIn"]) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    if (!status["profileCompleted"]) {
      Navigator.pushReplacementNamed(context, '/completeProfile');
      return;
    }

    if (status["role"] == "teacher") {
      Navigator.pushReplacementNamed(context, '/teacher');
    } else {
      Navigator.pushReplacementNamed(context, '/beranda');
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // ignore: deprecated_member_use, use_build_context_synchronously
                color: const Color(0xFF0A2A7A).withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // ignore: deprecated_member_use, use_build_context_synchronously
                color: const Color(0xFF0A2A7A).withOpacity(0.04),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ScaleTransition(
                      scale: animation,
                      child: Center(
                        child: Image.asset(
                          'lib/assets/images/logo_1.png',
                          width: size.width * 0.35,
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.012),
                    const Text(
                      'Belajar Geografi Jadi Lebih Interaktif',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        height: 1.6,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    SizedBox(height: size.height * 0.05),
                    SizedBox(
                      width: size.width * 0.12,
                      height: size.width * 0.12,
                      child: LoadingAnimationWidget.waveDots(
                        color: const Color(0xFF0A2A7A),
                        size: 30,
                      ),
                    ),
                    SizedBox(height: size.height * 0.025),
                    const Text(
                      'Memuat aplikasi...',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
