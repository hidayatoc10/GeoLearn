import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/services/gemini_service.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class AiChatView extends StatefulWidget {
  const AiChatView({super.key});

  @override
  State<AiChatView> createState() => _AiChatViewState();
}

bool isTyping = false;

class _AiChatViewState extends State<AiChatView> {
  final TextEditingController messageController = TextEditingController();

  final TextEditingController searchController = TextEditingController();
  String? currentChatId;
  List<Map<String, dynamic>> allHistory = [
    {"title": "Belajar Vulkanisme"},

    {"title": "Atmosfer dan Cuaca"},

    {"title": "Diskusi Gempa Bumi"},

    {"title": "Litosfer"},

    {"title": "Mitigasi Bencana"},
  ];

  List<Map<String, dynamic>> filteredHistory = [];
  final ScrollController scrollController = ScrollController();
  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,

          duration: const Duration(milliseconds: 300),

          curve: Curves.easeOut,
        );
      }
    });
  }

  final List<Map<String, dynamic>> messages = [
    {
      "role": "assistant",

      "message":
          "Halo 👋\nSaya AI Geografi.\nApa yang ingin kamu pelajari hari ini?",
    },
  ];
  Future<String> buildContext() async {
    final babSnapshot = await FirebaseFirestore.instance
        .collection('bab')
        .get();

    final materiSnapshot = await FirebaseFirestore.instance
        .collection('materi')
        .get();

    String context = '';

    /// BAB
    for (var doc in babSnapshot.docs) {
      final data = doc.data();

      context +=
          """
BAB:
Judul: ${data['title']}
Deskripsi: ${data['description']}
Semester: ${data['semester']}
Premium: ${data['isPremium']}

""";
    }

    /// MATERI
    for (var doc in materiSnapshot.docs) {
      final data = doc.data();

      context +=
          """
MATERI:
Judul: ${data['title']}
Deskripsi: ${data['description']}
Premium: ${data['isPremium']}

""";
    }

    return context;
  }

  Future<void> createNewChat(String firstMessage) async {
    final user = FirebaseAuth.instance.currentUser;
    final shortTitle = firstMessage.length > 25
        ? '${firstMessage.substring(0, 25)}...'
        : firstMessage;
    final doc = await FirebaseFirestore.instance.collection('ai_chats').add({
      'title': shortTitle,

      'uid': user!.uid,

      'createdAt': Timestamp.now(),
      'updatedAt': Timestamp.now(),
    });

    currentChatId = doc.id;
  }

  Future<void> saveMessage({
    required String role,
    required String message,
  }) async {
    if (currentChatId == null) {
      return;
    }

    await FirebaseFirestore.instance
        .collection('ai_chats')
        .doc(currentChatId)
        .collection('messages')
        .add({'role': role, 'message': message, 'createdAt': Timestamp.now()});

    await FirebaseFirestore.instance
        .collection('ai_chats')
        .doc(currentChatId)
        .update({'updatedAt': Timestamp.now()});
  }

  Future<void> loadHistory() async {
    final user = FirebaseAuth.instance.currentUser;

    final snapshot = await FirebaseFirestore.instance
        .collection('ai_chats')
        .where('uid', isEqualTo: user!.uid)
        .orderBy('updatedAt', descending: true)
        .get();

    setState(() {
      allHistory = snapshot.docs.map((e) {
        return {'id': e.id, 'title': e['title']};
      }).toList();

      filteredHistory = List.from(allHistory);
    });
  }

  @override
  void initState() {
    super.initState();

    loadHistory();
  }

  Future<void> loadChat(String chatId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('ai_chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt')
        .get();

    currentChatId = chatId;

    setState(() {
      messages.clear();

      for (var doc in snapshot.docs) {
        messages.add({'role': doc['role'], 'message': doc['message']});
      }
    });

    scrollToBottom();
  }

  bool isTyping = false;
  Future<void> searchHistory(String value) async {
    final user = FirebaseAuth.instance.currentUser;

    final snapshot = await FirebaseFirestore.instance
        .collection('ai_chats')
        .where('uid', isEqualTo: user!.uid)
        .get();

    List<Map<String, dynamic>> results = [];

    for (var chatDoc in snapshot.docs) {
      final title = chatDoc['title'].toString().toLowerCase();

      bool match = title.contains(value.toLowerCase());

      /// SEARCH MESSAGE
      final messagesSnapshot = await FirebaseFirestore.instance
          .collection('ai_chats')
          .doc(chatDoc.id)
          .collection('messages')
          .get();

      for (var messageDoc in messagesSnapshot.docs) {
        final text = messageDoc['message'].toString().toLowerCase();

        if (text.contains(value.toLowerCase())) {
          match = true;
          break;
        }
      }

      if (match) {
        results.add({'id': chatDoc.id, 'title': chatDoc['title']});
      }
    }

    setState(() {
      filteredHistory = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      drawer: Drawer(
        backgroundColor: Colors.white,

        child: Column(
          children: [
            /// HEADER
            Container(
              width: double.infinity,

              padding: const EdgeInsets.only(
                top: 60,
                left: 20,
                right: 20,
                bottom: 20,
              ),

              decoration: const BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF0047C7), Color(0xFF033287)],
                ),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'AI Geografi',

                    style: TextStyle(
                      fontFamily: 'Poppins',

                      fontSize: 22,

                      fontWeight: FontWeight.w700,

                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 6),

                  Text(
                    'Riwayat Percakapan',

                    style: TextStyle(
                      fontFamily: 'Poppins',

                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            /// SEARCH
            Padding(
              padding: const EdgeInsets.all(16),

              child: TextField(
                controller: searchController,

                onChanged: searchHistory,

                decoration: InputDecoration(
                  hintText: 'Cari history...',

                  prefixIcon: const Icon(Icons.search),

                  filled: true,

                  fillColor: const Color(0xFFF1F5F9),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),

                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            /// NEW CHAT
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xFF0047C7), Color(0xFF033287)],
                    ),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);

                      setState(() {
                        currentChatId = null;
                        messages.clear();

                        messages.add({
                          "role": "assistant",
                          "message":
                              "Halo 👋\nSaya AI Geografi.\nApa yang ingin kamu pelajari hari ini?",
                        });
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Chat Baru',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// HISTORY LIST
            Expanded(
              child: ListView.builder(
                itemCount: filteredHistory.length,

                itemBuilder: (context, index) {
                  final data = filteredHistory[index];

                  return ListTile(
                    trailing: GestureDetector(
                      onTap: () async {
                        final result = await showDialog(
                          context: context,

                          builder: (_) {
                            return Dialog(
                              backgroundColor: Colors.white,

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),

                              child: Padding(
                                padding: const EdgeInsets.all(24),

                                child: Column(
                                  mainAxisSize: MainAxisSize.min,

                                  children: [
                                    /// ICON
                                    Container(
                                      width: 70,
                                      height: 70,

                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.08),

                                        shape: BoxShape.circle,
                                      ),

                                      child: const Icon(
                                        Icons.delete_outline,

                                        color: Colors.red,

                                        size: 34,
                                      ),
                                    ),

                                    const SizedBox(height: 20),

                                    /// TITLE
                                    const Text(
                                      'Hapus Percakapan?',

                                      textAlign: TextAlign.center,

                                      style: TextStyle(
                                        fontFamily: 'Poppins',

                                        fontSize: 18,

                                        fontWeight: FontWeight.w700,

                                        color: Color(0xFF0A2A7A),
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    /// DESC
                                    const Text(
                                      'Riwayat chat akan dihapus permanen dan tidak dapat dikembalikan.',

                                      textAlign: TextAlign.center,

                                      style: TextStyle(
                                        fontFamily: 'Poppins',

                                        fontSize: 13,

                                        height: 1.6,

                                        color: Colors.black54,
                                      ),
                                    ),

                                    const SizedBox(height: 24),

                                    /// BUTTON
                                    Row(
                                      children: [
                                        /// CANCEL
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () {
                                              Navigator.pop(context, false);
                                            },

                                            style: OutlinedButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 14,
                                                  ),

                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),

                                            child: const Text(
                                              'Batal',

                                              style: TextStyle(
                                                fontFamily: 'Poppins',

                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 12),

                                        /// DELETE
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(context, true);
                                            },

                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,

                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 14,
                                                  ),

                                              elevation: 0,

                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),

                                            child: const Text(
                                              'Hapus',

                                              style: TextStyle(
                                                fontFamily: 'Poppins',

                                                color: Colors.white,

                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );

                        if (result != true) {
                          return;
                        }

                        /// DELETE SUBCOLLECTION
                        final messagesSnapshot = await FirebaseFirestore
                            .instance
                            .collection('ai_chats')
                            .doc(data['id'])
                            .collection('messages')
                            .get();

                        for (var doc in messagesSnapshot.docs) {
                          await doc.reference.delete();
                        }

                        /// DELETE CHAT
                        await FirebaseFirestore.instance
                            .collection('ai_chats')
                            .doc(data['id'])
                            .delete();

                        loadHistory();
                      },

                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                    ),
                    leading: const Icon(Icons.chat_bubble_outline),

                    title: Text(
                      data['title'],

                      style: const TextStyle(
                        fontFamily: 'Poppins',

                        fontSize: 13,
                      ),
                    ),

                    onTap: () async {
                      Navigator.pop(context);

                      await loadChat(data['id']);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      appBar: AppBar(
        centerTitle: true,

        title: const Text(
          'AI Geografi',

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

        /// BACK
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

        /// DRAWER BUTTON
        actions: [
          Builder(
            builder: (context) {
              return GestureDetector(
                onTap: () {
                  Scaffold.of(context).openDrawer();
                },

                child: const Padding(
                  padding: EdgeInsets.only(right: 14),

                  child: Icon(
                    Icons.menu_rounded,

                    size: 24,

                    color: Color(0xFF0A2A7A),
                  ),
                ),
              );
            },
          ),

          Padding(
            padding: const EdgeInsets.only(right: 14),

            child: Image.asset(
              'lib/assets/images/logo_1.png',

              width: 34,

              height: 34,
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          /// CHAT
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(18),

              itemCount: messages.length,

              itemBuilder: (context, index) {
                final data = messages[index];

                final isUser = data['role'] == 'user';

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,

                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),

                    padding: const EdgeInsets.all(14),

                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.82,
                    ),

                    decoration: BoxDecoration(
                      gradient: isUser
                          ? const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Color(0xFF0047C7), Color(0xFF033287)],
                            )
                          : null,
                      color: !isUser ? const Color(0xFFF1F5F9) : null,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        /// ICON AI
                        if (!isUser)
                          Container(
                            width: 34,
                            height: 34,

                            margin: const EdgeInsets.only(right: 10),

                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Color(0xFF0047C7), Color(0xFF033287)],
                              ),
                            ),

                            child: const Icon(
                              Icons.auto_awesome,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),

                        /// MESSAGE
                        Expanded(
                          child: Text(
                            data['message'],

                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              height: 1.8,

                              color: isUser ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (isTyping)
            LoadingAnimationWidget.waveDots(color: Colors.grey, size: 40),

          /// INPUT
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(14),

              decoration: const BoxDecoration(color: Colors.white),

              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      controller: messageController,

                      decoration: InputDecoration(
                        hintText: 'Tanyakan sesuatu...',

                        filled: true,

                        fillColor: const Color(0xFFF1F5F9),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),

                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  GestureDetector(
                    onTap: () async {
                      if (messageController.text.trim().isEmpty) {
                        return;
                      }

                      final userMessage = messageController.text;
                      if (currentChatId == null) {
                        await createNewChat(userMessage);

                        await loadHistory();
                      }

                      /// USER CHAT
                      setState(() {
                        messages.add({"role": "user", "message": userMessage});
                        scrollToBottom();

                        /// AI TYPING
                        isTyping = true;
                      });

                      /// SAVE USER MESSAGE
                      await saveMessage(role: 'user', message: userMessage);
                      FocusScope.of(context).unfocus();
                      messageController.clear();

                      /// FIREBASE CONTEXT
                      final contextt = await buildContext();

                      /// GEMINI
                      final response = await GeminiService.sendMessage(
                        message: userMessage,
                        context: contextt,
                      );
                      final cleanResponse = response
                          .replaceAll('**', '')
                          .replaceAll('##', '')
                          .replaceAll('*', '')
                          .replaceAll('- ', '• ')
                          .trim();

                      /// AI RESPONSE
                      setState(() {
                        isTyping = false;

                        messages.add({
                          "role": "assistant",

                          "message": cleanResponse,
                        });

                        scrollToBottom();
                      });

                      /// SAVE AI MESSAGE
                      await saveMessage(
                        role: 'assistant',
                        message: cleanResponse,
                      );
                    },

                    child: Container(
                      width: 54,
                      height: 54,

                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [Color(0xFF0047C7), Color(0xFF033287)],
                        ),
                      ),

                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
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
  }
}
