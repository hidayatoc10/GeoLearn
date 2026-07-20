import 'package:flutter/material.dart';
import 'package:golearn/views/akun/akun_view.dart';
import 'package:golearn/views/auth/complete_profile_view.dart';
import 'package:golearn/views/auth/login_view.dart';
import 'package:golearn/views/auth/lupa_pw_view.dart';
import 'package:golearn/views/auth/registrasi_view.dart';
import 'package:golearn/views/beranda/beranda_view.dart';
import 'package:golearn/views/quizz/quizz_view.dart';
import 'package:golearn/views/splash/loadingScreen.dart';
import 'package:golearn/views/materi/materi_view.dart';
import 'package:golearn/views/teacher/teacher_view.dart';
import 'package:golearn/views/video/video_view.dart';

Map<String, WidgetBuilder> appRoutes = {
  '/login': (context) => const LoginView(),
  '/register': (context) => const RegisterView(),
  '/lupaPw': (context) => const LupaPwView(),
  '/beranda': (context) => const BerandaView(),
  '/loading': (context) => const LoadingView(),
  '/materi': (context) => MateriView(
    onBack: () {
      Navigator.pop(context);
    },
  ),
  '/akun': (context) => const AkunView(),
  '/quizz': (context) => const QuizzView(),
  '/video': (context) => VideoView(),
  '/teacher': (context) => const TeacherView(),
  '/completeProfile': (context) => const CompleteProfileView(),
};
