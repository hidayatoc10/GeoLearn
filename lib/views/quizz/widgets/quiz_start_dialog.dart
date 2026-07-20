import 'package:flutter/material.dart';
import 'package:golearn/views/quizz/widgets/quiz_play_view.dart';

class QuizStartDialog extends StatefulWidget {
  final String title;
  final String quizId;

  const QuizStartDialog({super.key, required this.title, required this.quizId});

  @override
  State<QuizStartDialog> createState() => _QuizStartDialogState();
}

class _QuizStartDialogState extends State<QuizStartDialog> {
  int selectedMinute = 5;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),

      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(22),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              /// CLOSE
              Align(
                alignment: Alignment.topRight,

                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },

                  child: Container(
                    width: 42,
                    height: 42,

                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4D4D),

                      borderRadius: BorderRadius.circular(8),
                    ),

                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              /// TITLE
              const Text(
                'Quiz',

                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0A2A7A),
                ),
              ),

              const SizedBox(height: 20),

              /// DESCRIPTION
              Text(
                'Quiz bab ${widget.title} yang dapat menguji pengetahuan dan keterampilan Anda',

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  height: 1.7,
                  color: Color(0xFF0A2A7A),
                ),
              ),

              const SizedBox(height: 34),

              const Text(
                'Pilih durasi Quiz',

                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0A2A7A),
                ),
              ),

              const SizedBox(height: 18),

              /// DROPDOWN
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(30),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),

                      blurRadius: 10,

                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedMinute,
                    focusColor: Colors.transparent,
                    dropdownColor: Colors.white,
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Color(0xFFEAB308),
                      size: 30,
                    ),

                    items: const [
                      DropdownMenuItem(value: 5, child: Text('5 menit')),

                      DropdownMenuItem(value: 10, child: Text('10 menit')),
                    ],

                    onChanged: (value) {
                      setState(() {
                        selectedMinute = value!;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Note : makin sedikit waktu yang diambil, makin besar jumlah XP yang di dapat',

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: Color(0xFF0A2A7A),
                ),
              ),

              const SizedBox(height: 22),

              /// XP BOX
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(16),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),

                      blurRadius: 10,

                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: const Column(
                  children: [
                    Text(
                      'Contoh :',

                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFEAB308),
                      ),
                    ),

                    SizedBox(height: 10),

                    Text(
                      '5 soal 10 menit = +1 XP/soal',

                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A2A7A),
                      ),
                    ),

                    SizedBox(height: 6),

                    Text(
                      '5 soal 5 menit = +2 XP/soal',

                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A2A7A),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              /// BUTTON
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,

                      MaterialPageRoute(
                        builder: (_) => QuizPlayView(
                          title: widget.title,
                          durationMinute: selectedMinute,
                          quizId: widget.quizId,
                        ),
                      ),
                    );
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFACC15),

                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),

                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),

                  child: const Text(
                    'Konfirmasi',

                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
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
