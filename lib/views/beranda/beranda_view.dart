import 'package:awesome_bottom_bar/awesome_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:golearn/views/ai/ai_chat_view.dart';
import 'package:golearn/views/ai/konsulguru_view.dart';
import 'package:golearn/views/akun/akun_view.dart';
import 'package:golearn/views/beranda/beranda_content_view.dart';
import 'package:golearn/views/materi/materi_view.dart';
import 'package:golearn/views/quizz/quizz_view.dart';
import 'package:golearn/views/video/video_view.dart';

class BerandaView extends StatefulWidget {
  const BerandaView({super.key});

  @override
  State<BerandaView> createState() => _BerandaViewState();
}

class _BerandaViewState extends State<BerandaView> {
  int currentIndex = 0;

  late final PageController pageController;

  late final List<Widget> pages;

  final List<TabItem> items = [
    TabItem(icon: FontAwesomeIcons.houseChimney, title: 'Beranda'),

    TabItem(icon: FontAwesomeIcons.bookOpen, title: 'Materi'),

    TabItem(icon: FontAwesomeIcons.youtube, title: 'Video'),

    TabItem(icon: FontAwesomeIcons.clipboardList, title: 'Quiz'),

    TabItem(icon: FontAwesomeIcons.solidUser, title: 'Akun'),
  ];

  @override
  void initState() {
    super.initState();

    pageController = PageController();

    pages = [
      const BerandaContent(),
      MateriView(
        onBack: () {
          pageController.jumpToPage(0);

          setState(() {
            currentIndex = 0;
          });
        },
      ),
      VideoView(),
      const QuizzView(),
      const AkunView(),

      // MateriView(
      //   onBack: () {
      //     pageController.jumpToPage(0);

      //     setState(() {
      //       currentIndex = 0;
      //     });
      //   },
      // ),

      // const AkunView(),
    ];
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void changePage(int index) {
    pageController.jumpToPage(index);

    setState(() {
      currentIndex = index;
    });
  }

  bool isFabOpen = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      floatingActionButton: currentIndex == 3
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                /// KONSULTASI GURU
                AnimatedSlide(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  offset: isFabOpen ? Offset.zero : const Offset(0, 1),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: isFabOpen ? 1 : 0,
                    child: IgnorePointer(
                      ignoring: !isFabOpen,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: const [
                                  BoxShadow(
                                    blurRadius: 8,
                                    color: Colors.black12,
                                  ),
                                ],
                              ),
                              child: const Text(
                                "Konsultasi Guru",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFFFD54F),
                                    Color(0xFFFFB300),
                                  ],
                                ),
                              ),
                              child: FloatingActionButton(
                                heroTag: "guru",
                                elevation: 0,
                                splashColor: Colors.transparent,
                                highlightElevation: 0,
                                hoverElevation: 0,
                                focusElevation: 0,
                                backgroundColor: Colors.transparent,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => KonsultasiGuruView(),
                                    ),
                                  );
                                },
                                child: const Icon(
                                  Icons.support_agent,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                /// AI ASSISTANT
                AnimatedSlide(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  offset: isFabOpen ? Offset.zero : const Offset(0, 1),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: isFabOpen ? 1 : 0,
                    child: IgnorePointer(
                      ignoring: !isFabOpen,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: const [
                                  BoxShadow(
                                    blurRadius: 8,
                                    color: Colors.black12,
                                  ),
                                ],
                              ),
                              child: const Text(
                                "AI Assistant",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF0047C7),
                                    Color(0xFF033287),
                                  ],
                                ),
                              ),
                              child: FloatingActionButton(
                                heroTag: "ai",
                                elevation: 0,
                                splashColor: Colors.transparent,
                                highlightElevation: 0,
                                hoverElevation: 0,
                                focusElevation: 0,
                                backgroundColor: Colors.transparent,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AiChatView(),
                                    ),
                                  );
                                },
                                child: const Icon(
                                  Icons.auto_awesome,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                /// MAIN FAB
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0047C7), Color(0xFF033287)],
                    ),
                  ),
                  child: FloatingActionButton(
                    heroTag: "mainFab",
                    elevation: 0,
                    splashColor: Colors.transparent,
                    highlightElevation: 0,
                    hoverElevation: 0,
                    focusElevation: 0,
                    backgroundColor: Colors.transparent,
                    onPressed: () {
                      setState(() {
                        isFabOpen = !isFabOpen;
                      });
                    },
                    child: AnimatedRotation(
                      turns: isFabOpen ? 0.125 : 0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: Icon(
                        isFabOpen ? Icons.close : Icons.add,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ],
            ),
      body: SafeArea(
        child: PageView(
          controller: pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: pages,
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(top: 5, left: 8, right: 8, bottom: 8),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),

        child: BottomBarDefault(
          animated: false,
          items: items,

          indexSelected: currentIndex,

          onTap: (index) {
            changePage(index);
          },

          backgroundColor: Colors.transparent,

          color: Colors.grey,

          colorSelected: const Color(0xFF0A2A7A),
        ),
      ),
    );
  }
}
