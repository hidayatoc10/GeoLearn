import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:golearn/app/routes/routes.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/viewmodels/internet_viewmodel.dart';
import 'package:golearn/app/viewmodels/auth_viewmode.dart';
import 'package:golearn/app/viewmodels/materi_viewmodel.dart';
import 'package:golearn/app/viewmodels/quiz_viewmodel.dart';
import 'package:golearn/app/viewmodels/video_viewmodel.dart';
import 'package:golearn/views/splash/no_internet.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class AppInitializer extends StatefulWidget {
  final Widget child;

  const AppInitializer({super.key, required this.child});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  @override
  void initState() {
    super.initState();

    initApp();
  }

  Future<void> initApp() async {
    /// CHECK REFERRAL
    await checkReferralReward();

    /// CHECK AUTO PREMIUM
    await checkAutoPremium();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),

        ChangeNotifierProvider(create: (_) => InternetViewModel()),

        ChangeNotifierProvider(create: (_) => MateriViewModel()),

        ChangeNotifierProvider(create: (_) => VideoViewModel()),

        ChangeNotifierProvider(create: (_) => QuizViewModel()),
      ],

      child: Consumer<InternetViewModel>(
        builder: (context, internetVM, child) {
          return AppInitializer(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(useMaterial3: true, fontFamily: 'Poppins'),

              initialRoute: '/loading',

              routes: appRoutes,

              builder: (context, child) {
                if (!internetVM.hasInternet) {
                  return const NoInternetView();
                }

                return child!;
              },
            ),
          );
        },
      ),
    );
  }
}
