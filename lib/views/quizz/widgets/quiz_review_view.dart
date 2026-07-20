import 'package:flutter/material.dart';

class QuizReviewView extends StatefulWidget {
  final List<dynamic> questions;

  final List<int?> selectedAnswers;

  const QuizReviewView({
    super.key,
    required this.questions,
    required this.selectedAnswers,
  });

  @override
  State<QuizReviewView> createState() => _QuizReviewViewState();
}

class _QuizReviewViewState extends State<QuizReviewView> {
  int currentQuestion = 0;

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[currentQuestion];

    final selectedAnswer = widget.selectedAnswers[currentQuestion];

    final correctAnswer = question.correctAnswer;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            children: [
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
                                Navigator.popUntil(
                                  context,
                                  (route) => route.isFirst,
                                );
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

                            const SizedBox(width: 8),

                            if (selectedAnswer == null)
                              const Text(
                                '(Anda tidak menjawab soal ini)',

                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: Colors.orange,
                                ),
                              )
                            else if (selectedAnswer != correctAnswer)
                              const Text(
                                '(Jawaban kamu salah)',

                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: Colors.red,
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        /// PROGRESS
                        Row(
                          children: List.generate(widget.questions.length, (
                            index,
                          ) {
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

                        const SizedBox(height: 30),

                        /// QUESTION
                        Text(
                          question.question,

                          style: const TextStyle(
                            fontFamily: 'Poppins',

                            fontSize: 15,

                            height: 1.8,

                            color: Color(0xFF0A2A7A),
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Pilih jawaban',

                          style: TextStyle(
                            fontFamily: 'Poppins',

                            fontSize: 11,

                            color: Color(0xFF6B7280),
                          ),
                        ),

                        const SizedBox(height: 24),

                        /// ANSWERS
                        ...List.generate(question.answers.length, (index) {
                          final answer = question.answers[index];

                          Color bgColor = Colors.white;

                          Color textColor = const Color(0xFF0A2A7A);

                          if (index == correctAnswer) {
                            bgColor = Colors.green;

                            textColor = Colors.white;
                          } else if (selectedAnswer == index) {
                            bgColor = Colors.red;

                            textColor = Colors.white;
                          }

                          return Container(
                            width: double.infinity,

                            margin: const EdgeInsets.only(bottom: 14),

                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,

                              vertical: 16,
                            ),

                            decoration: BoxDecoration(
                              color: bgColor,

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

                                color: textColor,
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
                                  setState(() {
                                    currentQuestion--;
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
                              const SizedBox(),
                            if (currentQuestion < widget.questions.length - 1)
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

              const SizedBox(height: 18),

              /// PEMBAHASAN
              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(14),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Pembahasan :',

                      style: TextStyle(
                        fontFamily: 'Poppins',

                        fontWeight: FontWeight.w700,

                        color: Color(0xFF0A2A7A),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      question.explanation ?? "-",

                      style: const TextStyle(
                        fontFamily: 'Poppins',

                        fontSize: 12,

                        height: 1.8,

                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
