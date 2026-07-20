import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/models/chat_model.dart';
import 'package:golearn/views/ai/chat_guru_view.dart';
import 'package:intl/intl.dart';

class KonsultasiGuruView extends StatefulWidget {
  const KonsultasiGuruView({super.key});

  @override
  State<KonsultasiGuruView> createState() => _KonsultasiGuruViewState();
}

class _KonsultasiGuruViewState extends State<KonsultasiGuruView> {
  final TextEditingController searchController = TextEditingController();

  String searchText = '';
  final Map<String, String> schoolCache = {};
  Future<String> getSchoolCached(String npsn) async {
    if (schoolCache.containsKey(npsn)) {
      return schoolCache[npsn]!;
    }

    final school = await getSchoolName(npsn);

    schoolCache[npsn] = school;

    return school;
  }

  String formatChatTime(DateTime date) {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final chatDate = DateTime(date.year, date.month, date.day);

    final difference = today.difference(chatDate).inDays;

    if (difference == 0) {
      return DateFormat('HH:mm').format(date);
    }

    if (difference == 1) {
      return 'Kemarin';
    }

    if (date.year == now.year) {
      return DateFormat('dd MMM', 'id_ID').format(date);
    }

    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),

      appBar: AppBar(
        centerTitle: true,

        title: const Text(
          'Konsultasi Guru',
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

        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0A2A7A),
          ),
        ),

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
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0A2A7A), Color(0xFF123A9D)],
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Konsultasi Bersama Guru",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    "Pilih guru yang ingin Anda hubungi untuk bertanya atau berkonsultasi mengenai materi geografi.",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 12,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: "Cari guru...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'teacher')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allGuru = snapshot.data!.docs;

                final guruList = allGuru.where((doc) {
                  final guru = doc.data() as Map<String, dynamic>;

                  final name = (guru['name'] ?? '').toString().toLowerCase();

                  return name.contains(searchText);
                }).toList();

                if (guruList.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada guru yang ditemukan.'),
                  );
                }
                final studentId = FirebaseAuth.instance.currentUser!.uid;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: guruList.length,
                  itemBuilder: (context, index) {
                    final guru = guruList[index].data() as Map<String, dynamic>;

                    final teacherId = guruList[index].id;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatGuruView(
                              teacherId: teacherId,
                              teacherName: guru['name'],
                            ),
                          ),
                        );
                      },

                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),

                        padding: const EdgeInsets.all(14),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),

                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: const Color(0xFF0A2A7A),

                              backgroundImage:
                                  (guru['photoUrl'] != null &&
                                      guru['photoUrl'].toString().isNotEmpty)
                                  ? NetworkImage(guru['photoUrl'])
                                  : null,

                              child:
                                  (guru['photoUrl'] == null ||
                                      guru['photoUrl'].toString().isEmpty)
                                  ? Text(
                                      guru['name'][0].toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    guru['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  StreamBuilder<QuerySnapshot>(
                                    stream: FirebaseFirestore.instance
                                        .collection('chat_rooms')
                                        .where(
                                          'teacherId',
                                          isEqualTo: teacherId,
                                        )
                                        .where(
                                          'studentId',
                                          isEqualTo: studentId,
                                        )
                                        .snapshots(),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData ||
                                          snapshot.data!.docs.isEmpty) {
                                        return const Text(
                                          "Belum ada chat",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        );
                                      }
                                      final docs = snapshot.data?.docs ?? [];
                                      final room =
                                          snapshot.data!.docs.first.data()
                                              as Map<String, dynamic>;

                                      final lastMessage =
                                          (room['lastMessage'] ?? '')
                                              .toString();

                                      return Text(
                                        lastMessage.isEmpty
                                            ? 'Belum ada chat'
                                            : lastMessage,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('chat_rooms')
                                  .where('teacherId', isEqualTo: teacherId)
                                  .where('studentId', isEqualTo: studentId)
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData ||
                                    snapshot.data!.docs.isEmpty) {
                                  return const SizedBox();
                                }

                                final room =
                                    snapshot.data!.docs.first.data()
                                        as Map<String, dynamic>;

                                final unread = room['studentUnread'] ?? 0;

                                String timeText = '';

                                if (room['lastMessageTime'] != null) {
                                  final timestamp =
                                      room['lastMessageTime'] as Timestamp;

                                  timeText = formatChatTime(timestamp.toDate());
                                }

                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      timeText,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    if (unread > 0)
                                      Container(
                                        width: 22,
                                        height: 22,
                                        decoration: const BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            unread.toString(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          SizedBox(height: size.height * 0.01),
        ],
      ),
    );
  }
}
