import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/widgets/shimmer/materi_sub_shimmer.dart';
import 'package:golearn/app/widgets/shimmer/quizz_shimmer.dart';
import 'package:golearn/views/materi/materi_sub_view.dart';

class MateriView extends StatefulWidget {
  final VoidCallback onBack;

  const MateriView({super.key, required this.onBack});

  @override
  State<MateriView> createState() => _MateriViewState();
}

class _MateriViewState extends State<MateriView> {
  int selectedClass = 0;

  final List<String> kelas = ['Semua', 'Semester 1', 'Semester 2'];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),

      appBar: AppBar(
        centerTitle: true,
        leading: null,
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
        title: const Text(
          'Materi',

          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0A2A7A),
          ),
        ),

        backgroundColor: Colors.transparent,

        elevation: 0,

        scrolledUnderElevation: 0,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.05,
            vertical: size.height * 0.02,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              /// TAB SEMESTER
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

              SizedBox(height: size.height * 0.03),

              /// TITLE
              Text(
                selectedClass == 1
                    ? 'Semester 1'
                    : selectedClass == 2
                    ? 'Semester 2'
                    : 'Semua Materi',

                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),

              const SizedBox(height: 14),

              /// BAB LIST
              StreamBuilder<QuerySnapshot>(
                stream: selectedClass == 0
                    ? FirebaseFirestore.instance
                          .collection("bab")
                          .orderBy("order")
                          .snapshots()
                    : FirebaseFirestore.instance
                          .collection("bab")
                          .where("semester", isEqualTo: selectedClass)
                          .orderBy("order")
                          .snapshots(),

                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return QuizShimmer();
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),

                        child: Text("Comming soon..."),
                      ),
                    );
                  }

                  return Column(
                    children: List.generate(docs.length, (index) {
                      final data = docs[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),

                        child: MateriCard(
                          number: "${index + 1}.",

                          title: data["title"],

                          subtitle: data["description"],

                          isPremium: data["isPremium"] ?? false,

                          onTap: () async {
                            final user = FirebaseAuth.instance.currentUser;

                            if (user == null) return;

                            final isUserPremium =
                                await PremiumService.isPremium();

                            final isBabPremium = data["isPremium"] ?? false;

                            if (isBabPremium && !isUserPremium) {
                              ToastService.showToast(
                                // ignore: deprecated_member_use, use_build_context_synchronously
                                context,

                                backgroundColor: Colors.red[900]!,

                                message:
                                    'Materi ini hanya untuk pengguna premium. Silakan upgrade untuk mengaksesnya.',
                              );

                              return;
                            }

                            Navigator.push(
                              // ignore: deprecated_member_use, use_build_context_synchronously
                              context,

                              MaterialPageRoute(
                                builder: (_) => MateriSubView(babId: data.id),
                              ),
                            );
                          },
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MateriCard extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  final bool isPremium;
  final VoidCallback onTap;

  const MateriCard({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.isPremium,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        width: double.infinity,

        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(16),

          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),

        child: Row(
          children: [
            Text(
              number,

              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0A2A7A),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontFamily: 'Poppins',

                      fontSize: 11,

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
                        size: 10,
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
      ),
    );
  }
}
