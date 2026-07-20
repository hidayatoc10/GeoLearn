import 'package:flutter/material.dart';
import 'package:golearn/views/premium/payment_view.dart';

class PremiumView extends StatelessWidget {
  const PremiumView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        centerTitle: true,

        title: Text(
          "Premium",

          style: const TextStyle(
            fontFamily: 'Poppins',

            fontSize: 16,

            fontWeight: FontWeight.w600,

            color: Color(0xFF0A2A7A),
          ),
        ),

        backgroundColor: Colors.transparent,

        elevation: 0,

        scrolledUnderElevation: 0,

        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },

          child: const Icon(
            Icons.arrow_back_ios_new_rounded,

            size: 20,
            color: Color(0xFF0A2A7A),
          ),
        ),

        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaymentView()),
              );
            },

            icon: const Icon(
              Icons.arrow_forward_ios_rounded,

              size: 20,
              color: Color(0xFF0A2A7A),
            ),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),

            boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black12)],
          ),

          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - 180,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    Image.asset("lib/assets/images/gambar3.png", height: 120),

                    const SizedBox(height: 15),

                    const Text(
                      "Upgrade Premium",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xff0A2A7A),
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "Akses semua materi, video, dan fitur premium lainnya",
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 15),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffFFCC33),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        "RP15.000",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xff0A2A7A),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    buildBenefit(
                      Icons.menu_book,
                      "Akses semua materi tanpa batas waktu",
                    ),

                    buildBenefit(Icons.play_circle, "Video story maps lengkap"),

                    buildBenefit(Icons.quiz, "Quiz tanpa batas"),
                    const Spacer(),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xffFFCC33),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PaymentView(),
                            ),
                          );
                        },
                        child: const Text(
                          "Upgrade Sekarang",
                          style: TextStyle(
                            color: Color(0xff0A2A7A),
                            fontWeight: FontWeight.bold,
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
      ),
    );
  }

  Widget buildBenefit(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xff0A2A7A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title)),
        ],
      ),
    );
  }
}
