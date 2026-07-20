import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/viewmodels/auth_viewmode.dart';
import 'package:golearn/app/viewmodels/quiz_viewmodel.dart';
import 'package:golearn/app/widgets/shimmer/quizz_shimmer.dart';
import 'package:golearn/views/quizz/widgets/quiz_start_dialog.dart';
import 'package:provider/provider.dart';

class QuizzView extends StatefulWidget {
  const QuizzView({super.key});

  @override
  State<QuizzView> createState() => _QuizzViewState();
}

class _QuizzViewState extends State<QuizzView> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<QuizViewModel>().getQuiz();
    });
  }

  int selectedClass = 0;

  final List<String> kelas = ['Semua', 'Semester 1', 'Semester 2'];
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),

            child: Image.asset(
              'lib/assets/images/logo_1.png',

              width: 34,

              height: 34,
            ),
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        title: const Text(
          'Quizz',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0A2A7A),
          ),
        ),
      ),
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Kategori Quizz',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
              SizedBox(height: size.height * 0.018),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: List.generate(kelas.length, (index) {
                    bool isSelected = selectedClass == index;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedClass = index;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 100),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color(0xFF0047C7),
                                      Color(0xFF033287),
                                    ],
                                  )
                                : null,
                            color: !isSelected ? Colors.transparent : null,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              kelas[index],
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              SizedBox(height: size.height * 0.025),
              Consumer<QuizViewModel>(
                builder: (context, vm, child) {
                  if (vm.isLoading) {
                    return const QuizShimmer();
                  }

                  final dataQuiz = selectedClass == 0
                      ? vm.quizzes
                      : vm.quizzes
                            .where((e) => e.semester == selectedClass)
                            .toList();
                  if (dataQuiz.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 60),

                      child: const Column(
                        children: [
                          Text(
                            'Coming Soon...',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF374151),
                            ),
                          ),

                          SizedBox(height: 8),

                          Text(
                            'Quiz Semester 2 sedang disiapkan',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return Column(
                    children: List.generate(dataQuiz.length, (index) {
                      final data = dataQuiz[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),

                        child: GestureDetector(
                          onTap: () async {
                            final isPremium = await PremiumService.isPremium();

                            if (data.isPremium && !isPremium) {
                              ToastService.showToast(
                                context,

                                backgroundColor: Colors.red[900]!,

                                message:
                                    'Quiz premium hanya untuk pengguna premium',
                              );

                              return;
                            }

                            showDialog(
                              context: context,

                              barrierDismissible: false,

                              builder: (_) => QuizStartDialog(
                                title: data.title,

                                quizId: data.id,
                              ),
                            );
                          },

                          child: QuizCard(
                            title: data.title,

                            soal: '${data.totalQuestion} Soal',

                            color: const Color(0xFFFFF3E8),

                            isPremium: data.isPremium,
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
              SizedBox(height: size.height * 0.03),
            ],
          ),
        ),
      ),
    );
  }
}

class QuizCard extends StatelessWidget {
  final String title;
  final String soal;
  final Color color;
  final bool isPremium;

  const QuizCard({
    super.key,
    required this.title,
    required this.soal,
    required this.color,
    required this.isPremium,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  soal,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isPremium
                  ? const Color(0xFFFFF7E7)
                  : const Color(0xFFEFFAF1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                if (isPremium)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: FaIcon(
                      FontAwesomeIcons.crown,
                      size: 9,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                Text(
                  isPremium ? 'Premium' : 'Gratis',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isPremium
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFF16A34A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
