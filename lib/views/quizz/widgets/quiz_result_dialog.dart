import 'package:flutter/material.dart';
import 'package:golearn/views/quizz/widgets/quiz_review_view.dart';

class QuizResultDialog extends StatelessWidget {
  final int correct;
  final int wrong;

  final List questions;
  final List<int?> selectedAnswers;
  final int xp;
  final bool canGetXp;
  final int score;
  const QuizResultDialog({
    super.key,
    required this.correct,
    required this.wrong,
    required this.questions,
    required this.selectedAnswers,
    required this.xp,
    required this.canGetXp,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final totalQuestion = questions.length;

    return Dialog(
      backgroundColor: Colors.white,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),

      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Text(
                'Quiz sudah selesai',

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0A2A7A),
                ),
              ),

              const SizedBox(height: 20),

              /// RESULT ITEM
              Wrap(
                spacing: 6,
                runSpacing: 6,

                children: List.generate(totalQuestion, (index) {
                  final selected = selectedAnswers[index];

                  final correctAnswer = questions[index].correctAnswer;

                  final isCorrect = selected == correctAnswer;

                  return Container(
                    width: 24,
                    height: 24,

                    decoration: BoxDecoration(
                      color: isCorrect ? Colors.green : Colors.red,

                      borderRadius: BorderRadius.circular(4),
                    ),

                    child: Center(
                      child: Text(
                        '${index + 1}',

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 20),

              /// RESULT BOX
              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),

                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),

                child: Column(
                  children: [
                    Text(
                      'Benar : $correct',

                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Salah : $wrong',

                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),

                    Text(
                      'Skor : $score',

                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A2A7A),
                      ),
                    ),
                    const SizedBox(height: 8),

                    canGetXp
                        ? Text(
                            'Total XP : +$xp',

                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A2A7A),
                            ),
                          )
                        : Column(
                            children: [
                              const Text(
                                'XP sudah pernah diklaim 🎉',

                                textAlign: TextAlign.center,

                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.orange,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                'Kamu sudah mendapatkan XP dari quiz ini sebelumnya',

                                textAlign: TextAlign.center,

                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// BUTTON
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,

                      MaterialPageRoute(
                        builder: (_) => QuizReviewView(
                          questions: questions,

                          selectedAnswers: selectedAnswers,
                        ),
                      ),
                    );
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A2A7A),

                    padding: const EdgeInsets.symmetric(vertical: 14),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  child: const Text(
                    'Cek Pembahasan',

                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,

                      color: Colors.white,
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
