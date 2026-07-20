import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/models/question_model.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/widgets/shimmer/quiz_play_shimmer.dart';
import 'package:golearn/views/quizz/widgets/quiz_result_dialog.dart';
import 'package:golearn/views/quizz/widgets/quiz_unfinished_dialog.dart';

class QuizPlayView extends StatefulWidget {
  final String title;
  final int durationMinute;
  final String quizId;

  const QuizPlayView({
    super.key,
    required this.title,
    required this.durationMinute,
    required this.quizId,
  });

  @override
  State<QuizPlayView> createState() => _QuizPlayViewState();
}

class _QuizPlayViewState extends State<QuizPlayView> {
  late int remainingTime;

  late Timer timer;
  Future<bool> saveQuizProgress({
    required int correct,
    required int wrong,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    /// =========================
    /// XP PER SOAL
    /// =========================

    int xpPerQuestion = widget.durationMinute == 5 ? 2 : 1;
    final totalXp = correct * xpPerQuestion;

    /// =========================
    /// CEK SUDAH PERNAH DAPAT XP?
    /// =========================

    final existing = await FirebaseFirestore.instance
        .collection('user_progress')
        .doc(uid)
        .collection('quiz_progress')
        .where('quizId', isEqualTo: widget.quizId)
        .where('xpClaimed', isEqualTo: true)
        .get();

    bool canGetXp = existing.docs.isEmpty;

    /// =========================
    /// SAVE HISTORY QUIZ
    /// =========================

    await FirebaseFirestore.instance
        .collection('user_progress')
        .doc(uid)
        .collection('quiz_progress')
        .add({
          'quizId': widget.quizId,

          'title': widget.title,

          'correct': correct,

          'wrong': wrong,

          'score': ((correct / questions.length) * 100).toInt(),

          'totalQuestion': questions.length,

          'selectedAnswers': selectedAnswers,

          'duration': widget.durationMinute,

          'xp': canGetXp ? totalXp : 0,

          'xpClaimed': canGetXp,

          'completedAt': Timestamp.now(),
        });

    /// =========================
    /// TAMBAH XP
    /// =========================

    if (canGetXp) {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'totalPoint': FieldValue.increment(totalXp),
      });
      await checkReferralReward();
    }
    return canGetXp;
  }

  int currentQuestion = 0;
  List<QuestionModel> questions = [];
  List<int?> selectedAnswers = List.generate(10, (_) => null);
  Future<void> loadQuestions() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('quiz')
        .doc(widget.quizId)
        .collection('questions')
        .orderBy('order')
        .get();

    questions = snapshot.docs.map((e) {
      return QuestionModel.fromFirestore(e.id, e.data());
    }).toList();

    selectedAnswers = List.generate(questions.length, (_) => null);

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    loadQuestions();
    remainingTime = widget.durationMinute * 60;

    startTimer();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        timer.cancel();

        showResult();
      }
    });
  }

  String formatTime(int second) {
    final minute = second ~/ 60;

    final sec = second % 60;

    return '${minute.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void showResult() async {
    int correct = 0;

    for (int i = 0; i < questions.length; i++) {
      if (selectedAnswers[i] == questions[i].correctAnswer) {
        correct++;
      }
    }

    final wrong = questions.length - correct;
    final score = ((correct / questions.length) * 100).toInt();

    /// XP
    int xpPerQuestion = widget.durationMinute == 5 ? 2 : 1;

    final totalXp = correct * xpPerQuestion;

    final canGetXp = await saveQuizProgress(correct: correct, wrong: wrong);

    /// RESULT
    if (mounted) {
      showDialog(
        context: context,

        barrierDismissible: false,

        builder: (_) => QuizResultDialog(
          score: score,
          correct: correct,

          wrong: wrong,

          xp: totalXp,

          canGetXp: canGetXp,

          questions: questions,

          selectedAnswers: selectedAnswers,
        ),
      );
    }
  }

  @override
  void dispose() {
    timer.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return const QuizPlayShimmer();
    }
    final data = questions[currentQuestion];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            children: [
              /// HEADER
              const SizedBox(height: 26),

              /// CARD
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(18),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(18),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),

                          blurRadius: 10,

                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        /// TOP
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'lib/assets/images/logo_1.png',

                                  width: 42,
                                ),

                                const SizedBox(width: 6),

                                const Text(
                                  'GeoLearn',

                                  style: TextStyle(
                                    fontFamily: 'Poppins',

                                    fontSize: 12,

                                    fontWeight: FontWeight.w700,

                                    color: Color(0xFF0A2A7A),
                                  ),
                                ),
                              ],
                            ),

                            GestureDetector(
                              onTap: () {
                                final unanswered = selectedAnswers.contains(
                                  null,
                                );

                                if (unanswered) {
                                  showDialog(
                                    context: context,

                                    builder: (_) => QuizUnfinishedDialog(
                                      onConfirm: () {
                                        Navigator.pop(context);

                                        timer.cancel();

                                        showResult();
                                      },
                                    ),
                                  );
                                } else {
                                  timer.cancel();

                                  showResult();
                                }
                              },

                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,

                                  vertical: 8,
                                ),

                                decoration: BoxDecoration(
                                  color: const Color(0xFF0A2A7A),

                                  borderRadius: BorderRadius.circular(30),
                                ),

                                child: const Text(
                                  'Selesai',

                                  style: TextStyle(
                                    fontFamily: 'Poppins',

                                    fontSize: 12,

                                    fontWeight: FontWeight.w700,

                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        /// NUMBER
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            Text(
                              'No ${currentQuestion + 1}',

                              style: const TextStyle(
                                fontFamily: 'Poppins',

                                fontSize: 18,

                                fontWeight: FontWeight.w700,

                                color: Color(0xFF0A2A7A),
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,

                                vertical: 8,
                              ),

                              decoration: BoxDecoration(
                                color: const Color(0xFFFACC15),

                                borderRadius: BorderRadius.circular(30),
                              ),

                              child: Text(
                                formatTime(remainingTime),

                                style: const TextStyle(
                                  fontFamily: 'Poppins',

                                  fontWeight: FontWeight.w700,

                                  color: Color(0xFF0A2A7A),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        /// PROGRESS
                        Row(
                          children: List.generate(questions.length, (index) {
                            return Expanded(
                              child: Container(
                                height: 5,

                                margin: const EdgeInsets.only(right: 4),

                                decoration: BoxDecoration(
                                  color: index <= currentQuestion
                                      ? const Color(0xFFEAB308)
                                      : const Color(0xFFFDE68A),

                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 32),

                        /// QUESTION
                        Text(
                          data.question,

                          style: const TextStyle(
                            fontFamily: 'Poppins',

                            fontSize: 15,

                            height: 1.8,

                            color: Color(0xFF0A2A7A),
                          ),
                        ),

                        const SizedBox(height: 34),

                        /// ANSWER
                        ...List.generate(data.answers.length, (index) {
                          final answer = data.answers[index];

                          final selected =
                              selectedAnswers[currentQuestion] == index;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedAnswers[currentQuestion] = index;
                              });
                            },

                            child: Container(
                              width: double.infinity,

                              margin: const EdgeInsets.only(bottom: 16),

                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,

                                vertical: 16,
                              ),

                              decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xFF0A2A7A)
                                    : Colors.white,

                                borderRadius: BorderRadius.circular(10),

                                border: Border.all(
                                  color: const Color(0xFFB4C6FC),
                                ),
                              ),

                              child: Text(
                                '${String.fromCharCode(65 + index)}. $answer',

                                style: TextStyle(
                                  fontFamily: 'Poppins',

                                  fontSize: 13,

                                  color: selected
                                      ? Colors.white
                                      : const Color(0xFF0A2A7A),
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 30),

                        /// BUTTON
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            if (currentQuestion > 0)
                              GestureDetector(
                                onTap: () {
                                  if (currentQuestion > 0) {
                                    setState(() {
                                      currentQuestion--;
                                    });
                                  }
                                },

                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,

                                    vertical: 12,
                                  ),

                                  decoration: BoxDecoration(
                                    color: Colors.white,

                                    borderRadius: BorderRadius.circular(30),

                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),

                                        blurRadius: 8,

                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),

                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.arrow_back_ios_new_rounded,

                                        size: 16,

                                        color: Color(0xFF0A2A7A),
                                      ),

                                      SizedBox(width: 6),

                                      Text(
                                        'Back',

                                        style: TextStyle(
                                          fontFamily: 'Poppins',

                                          color: Color(0xFF0A2A7A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              const SizedBox(width: 100),
                            if (currentQuestion < questions.length - 1)
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    currentQuestion++;
                                  });
                                },

                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),

                                  decoration: BoxDecoration(
                                    color: Colors.white,

                                    borderRadius: BorderRadius.circular(30),

                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),

                                  child: const Row(
                                    children: [
                                      Text(
                                        'Next',

                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          color: Color(0xFF0A2A7A),
                                        ),
                                      ),

                                      SizedBox(width: 6),

                                      Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 16,
                                        color: Color(0xFF0A2A7A),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              const SizedBox(),
                          ],
                        ),
                      ],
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
