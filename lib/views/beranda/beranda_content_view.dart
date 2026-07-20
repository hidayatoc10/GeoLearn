import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/widgets/shimmer/beranda_shimmer.dart';
import 'package:golearn/views/beranda/widget/header_section.dart';
import 'package:golearn/views/beranda/widget/menu_card.dart';
import 'package:golearn/views/beranda/widget/premium_card.dart';
import 'package:golearn/views/materi/materi_sub_view.dart';
import 'package:golearn/views/premium/premium_status_view.dart';
import 'package:golearn/views/video/video_view.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:url_launcher/url_launcher.dart';

class BerandaContent extends StatefulWidget {
  const BerandaContent({super.key});

  @override
  State<BerandaContent> createState() => _BerandaContentState();
}

class _BerandaContentState extends State<BerandaContent> {
  Future<void> checkProfile() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    if (!doc.exists) return;

    final data = doc.data()!;

    final npsn = data["npsn"];

    if (npsn == null || npsn == 0 || npsn.toString().length != 8) {
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/completeProfile',
        (route) => false,
      );
    }
  }

  bool hasShownPremiumDialog = false;
  void checkPremiumStatus() {
    if (userData == null) return;

    final status = userData!['premiumStatus'];
    final approvedSeen = userData!['premiumApprovedSeen'] ?? false;

    // hanya tampil sekali saat approved
    if (status == 'approved' && !approvedSeen) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const PremiumStatusDialog(status: 'approved'),
        );

        final uid = FirebaseAuth.instance.currentUser!.uid;

        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'premiumApprovedSeen': true,
        });
      });
    }
    // pending dan rejected tetap muncul setiap buka halaman
    else if (status == 'pending' || status == 'rejected') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (_) => PremiumStatusDialog(status: status),
        );
      });
    }
  }

  Map<String, dynamic>? userData;
  int selectedSemester = 1;
  Future<void> openDownloadPortal() async {
    final Uri url = Uri.parse(
      'https://tanahair.indonesia.go.id/portal-web/unduh',
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Tidak dapat membuka halaman');
    }
  }

  List<Map<String, dynamic>> babList = [];
  @override
  void initState() {
    super.initState();
    checkProfile();
    getBab();
    initPremium();
  }

  Future<void> initPremium() async {
    /// CHECK PREMIUM
    await checkAutoPremium();

    /// REFRESH USER DATA
    await getUser();

    if (mounted) {
      setState(() {});
    }
  }

  bool isLoadingBab = true;
  Future<void> getBab() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('bab')
        .where('semester', isEqualTo: selectedSemester)
        .orderBy('order')
        .get();

    babList = snapshot.docs.map((e) {
      return {...e.data(), 'id': e.id};
    }).toList();

    setState(() {
      isLoadingBab = false;
    });
  }

  Future<void> getUser() async {
    User? user = FirebaseAuth.instance.currentUser;

    final data = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();

    if (mounted) {
      setState(() {
        userData = data.data();
      });
      checkPremiumStatus();
    }
  }

  Future<void> openLink(String url) async {
    final Uri uri = Uri.parse(url);

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget semesterButton(int semester) {
    final isSelected = selectedSemester == semester;

    return GestureDetector(
      onTap: () async {
        setState(() {
          selectedSemester = semester;
          isLoadingBab = true;
        });

        await getBab();
      },

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF0047C7), Color(0xFF033287)],
                )
              : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Text(
          'Semester $semester',

          style: TextStyle(
            fontSize: 13,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,

            color: isSelected ? Colors.white : const Color(0xFF0A2A7A),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (userData == null) {
      return const BerandaShimmer();
    }
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),

      children: [
        HeaderSection(name: userData!['name'] ?? 'User'),

        const SizedBox(height: 20),

        PremiumCard(
          isPremium: userData!['isPremium'] ?? false,
          premiumStatus: userData!['premiumStatus'],
        ),

        const SizedBox(height: 20),
        const Text(
          'Kategori',

          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0A2A7A),
          ),
        ),

        const SizedBox(height: 18),

        Row(
          children: [
            semesterButton(1),

            const SizedBox(width: 12),

            semesterButton(2),
          ],
        ),

        const SizedBox(height: 20),

        const Text(
          'Materi Pembelajaran',

          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0A2A7A),
          ),
        ),

        const SizedBox(height: 20),
        SizedBox(
          child: isLoadingBab
              ? SizedBox(
                  height: 340,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 2,
                    separatorBuilder: (_, __) => const SizedBox(width: 18),
                    itemBuilder: (_, __) {
                      return Shimmer(
                        duration: const Duration(seconds: 2),
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.65,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      );
                    },
                  ),
                )
              /// JIKA TIDAK ADA MATERI
              : babList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 50,
                        color: Colors.grey[400],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Comming soon...',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox(
                  height: 340,

                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,

                    itemCount: babList.length,

                    itemBuilder: (context, index) {
                      final data = babList[index];

                      return Container(
                        width: MediaQuery.of(context).size.width * 0.65,
                        margin: const EdgeInsets.only(right: 18),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// COVER
                            ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(22),
                                topRight: Radius.circular(22),
                              ),
                              child: Image.network(
                                data['coverImage'],
                                height: 120,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),

                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    /// TITLE
                                    Text(
                                      data['title'],
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0A2A7A),
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    /// DESCRIPTION
                                    Expanded(
                                      child: Text(
                                        data['description'],
                                        maxLines: 4,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 13,
                                          height: 1.6,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    /// BUTTON
                                    SizedBox(
                                      width: double.infinity,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          gradient: const LinearGradient(
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            colors: [
                                              Color(0xFF0047C7),
                                              Color(0xFF033287),
                                            ],
                                          ),
                                        ),
                                        child: ElevatedButton(
                                          onPressed: () {
                                            if (data['isPremium'] == true &&
                                                userData!['isPremium'] !=
                                                    true) {
                                              ToastService.showToast(
                                                context,
                                                backgroundColor:
                                                    Colors.red[900]!,
                                                message:
                                                    'Materi ini hanya untuk pengguna premium. Silakan upgrade untuk mengaksesnya.',
                                              );
                                              return;
                                            }

                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => MateriSubView(
                                                  babId: data['id'],
                                                ),
                                              ),
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            shadowColor: Colors.transparent,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          child: const Text(
                                            'Mulai Belajar',
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
        const SizedBox(height: 20),

        const Text(
          'Fitur Lainnya',
          style: TextStyle(
            color: Color(0xFF0A2A7A),

            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 15),

        GridView.count(
          shrinkWrap: true,

          physics: const NeverScrollableScrollPhysics(),

          crossAxisCount: 2,

          childAspectRatio: 0.88,

          crossAxisSpacing: 14,

          mainAxisSpacing: 14,

          children: [
            MenuCard(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return VideoView();
                    },
                  ),
                );
              },
              image: 'lib/assets/images/gambar6.png',

              title: 'Story Maps',

              subtitle: 'Pembelajaran interaktif dengan peta',

              bgColor: Color(0xFFEEE9FF),
            ),

            MenuCard(
              onTap: () {
                Navigator.pushNamed(context, '/quizz');
              },
              image: 'lib/assets/images/gambar7.png',

              title: 'Quiz',

              subtitle: 'Uji pemahaman dengan latihan soal',

              bgColor: Color(0xFFFFF1E7),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Inna Geoportal',
          style: TextStyle(
            color: Color(0xFF0A2A7A),
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 15),
        Container(
          width: double.infinity,

          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius: BorderRadius.circular(20),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),

                child: Image.network(
                  'https://tse3.mm.bing.net/th/id/OIP.1vbVLzIoUFbsDtyHjdbuuAHaFj?r=0&rs=1&pid=ImgDetMain&o=7&rm=3',

                  width: 90,
                  height: 90,

                  fit: BoxFit.cover,

                  errorBuilder: (_, __, ___) {
                    return Container(
                      width: 90,
                      height: 90,

                      color: const Color(0xFFF3F4F6),

                      child: const Icon(
                        Icons.public,
                        size: 40,
                        color: Color(0xFF0A2A7A),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Portal Unduh BIG',

                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A2A7A),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Unduh berbagai data geospasial resmi Indonesia yang disediakan oleh Badan Informasi Geospasial (BIG).',

                      maxLines: 3,

                      overflow: TextOverflow.ellipsis,

                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        height: 1.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),

                    const SizedBox(height: 14),

                    Align(
                      alignment: Alignment.centerRight,

                      child: InkWell(
                        onTap: openDownloadPortal,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),

                          decoration: BoxDecoration(
                            color: const Color(0xFFFFC83D),

                            borderRadius: BorderRadius.circular(20),
                          ),

                          child: const Text(
                            'Selengkapnya',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0A2A7A),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
