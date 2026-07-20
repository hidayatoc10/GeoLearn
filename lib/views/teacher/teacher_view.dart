import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/viewmodels/auth_viewmode.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'teacher_chat_view.dart';

class TeacherView extends StatefulWidget {
  const TeacherView({super.key});

  @override
  State<TeacherView> createState() => _TeacherViewState();
}

class _TeacherViewState extends State<TeacherView> {
  @override
  Widget build(BuildContext context) {
    final teacherId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),

      appBar: AppBar(
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final auth = Provider.of<AuthViewModel>(context, listen: false);

              await auth.logout();

              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
        title: const Text(
          "Konsultasi Siswa",
          style: TextStyle(
            fontFamily: "Poppins",
            color: Color(0xFF0A2A7A),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('chat_rooms')
            .where('teacherId', isEqualTo: teacherId)
            .orderBy('lastMessageTime', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final rooms = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            return (data['lastMessage'] ?? '').toString().trim().isNotEmpty;
          }).toList();

          if (rooms.isEmpty) {
            return const Center(
              child: Text("Belum ada siswa yang menghubungi"),
            );
          }

          return ListView.builder(
            itemCount: rooms.length,

            itemBuilder: (context, index) {
              final room = rooms[index];

              final data = room.data() as Map<String, dynamic>;

              final unread = data.containsKey('teacherUnread')
                  ? data['teacherUnread']
                  : 0;

              final timestamp = room['lastMessageTime'] as Timestamp?;

              String timeText = '';

              if (timestamp != null) {
                timeText = DateFormat('HH:mm').format(timestamp.toDate());
              }

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(room['studentId'])
                    .get(),

                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData ||
                      userSnapshot.data?.data() == null) {
                    return const SizedBox();
                  }

                  final student =
                      userSnapshot.data!.data() as Map<String, dynamic>;

                  return ListTile(
                    leading: CircleAvatar(
                      child: Text(student['name'][0].toUpperCase()),
                    ),

                    title: Text(student['name']),

                    subtitle: Text(
                      room['lastMessage'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        Text(
                          timeText,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 4),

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
                    ),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TeacherChatView(
                            roomId: room.id,
                            studentName: student['name'],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
