import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TeacherChatView extends StatefulWidget {
  final String roomId;
  final String studentName;

  const TeacherChatView({
    super.key,
    required this.roomId,
    required this.studentName,
  });

  @override
  State<TeacherChatView> createState() => _TeacherChatViewState();
}

class _TeacherChatViewState extends State<TeacherChatView> {
  final TextEditingController controller = TextEditingController();
  Future<void> deleteForEveryone(String messageId) async {
    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .collection('messages')
        .doc(messageId)
        .update({'deletedForEveryone': true, 'message': 'Pesan telah dihapus'});
  }

  Future<void> editMessage(String messageId, String oldMessage) async {
    final editController = TextEditingController(text: oldMessage);

    final result = await showDialog<String>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Pesan"),
          content: TextField(controller: editController),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, editController.text.trim());
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );

    if (result == null || result.isEmpty) return;

    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .collection('messages')
        .doc(messageId)
        .update({'message': result, 'isEdited': true});
  }

  Future<void> markAsRead() async {
    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .update({'teacherUnread': 0});

    final unreadMessages = await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .get();

    for (final doc in unreadMessages.docs) {
      await doc.reference.update({'isRead': true});
    }
  }

  @override
  void initState() {
    super.initState();

    markAsRead();
  }

  Future<void> sendMessage() async {
    if (controller.text.trim().isEmpty) return;

    final uid = FirebaseAuth.instance.currentUser!.uid;

    final text = controller.text.trim();

    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .collection('messages')
        .add({
          'senderId': uid,
          'message': text,
          'createdAt': FieldValue.serverTimestamp(),
          'isRead': false,
          'isEdited': false,
          'deletedForEveryone': false,
        });

    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .update({
          'lastMessage': controller.text.trim(),
          'lastMessageTime': FieldValue.serverTimestamp(),
          'lastSenderId': uid,

          // notif ke siswa
          'studentUnread': FieldValue.increment(1),
        });

    controller.clear();
  }

  Widget buildReadIcon(bool isRead) {
    if (isRead) {
      return const Icon(Icons.done_all, size: 16, color: Colors.blue);
    }

    return const Icon(Icons.done, size: 16, color: Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(widget.studentName)),

      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chat_rooms')
                  .doc(widget.roomId)
                  .collection('messages')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,

                  itemCount: messages.length,

                  itemBuilder: (context, index) {
                    final doc = messages[index];

                    final data = doc.data() as Map<String, dynamic>;

                    final isMe = data['senderId'] == uid;

                    String timeText = '';

                    if (data['createdAt'] != null) {
                      final date = (data['createdAt'] as Timestamp).toDate();

                      timeText = DateFormat('HH:mm').format(date);
                    }

                    return GestureDetector(
                      onLongPress: isMe
                          ? () {
                              showModalBottomSheet(
                                context: context,
                                builder: (_) {
                                  return SafeArea(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ListTile(
                                          leading: const Icon(Icons.edit),
                                          title: const Text('Edit'),
                                          onTap: () {
                                            Navigator.pop(context);

                                            editMessage(
                                              doc.id,
                                              data['message'] ?? '',
                                            );
                                          },
                                        ),

                                        ListTile(
                                          leading: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          title: const Text(
                                            'Hapus Untuk Semua Orang',
                                          ),
                                          onTap: () {
                                            Navigator.pop(context);

                                            deleteForEveryone(doc.id);
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            }
                          : null,

                      child: Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,

                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),

                          padding: const EdgeInsets.all(12),

                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),

                          decoration: BoxDecoration(
                            color: isMe ? Colors.blue : Colors.white,

                            borderRadius: BorderRadius.circular(16),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                data['deletedForEveryone'] == true
                                    ? 'Pesan telah dihapus'
                                    : data['message'] ?? '',
                                style: TextStyle(
                                  color: isMe ? Colors.white : Colors.black,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (data['isEdited'] == true)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: Text(
                                        'diedit',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isMe
                                              ? Colors.white70
                                              : Colors.grey,
                                        ),
                                      ),
                                    ),

                                  Text(
                                    timeText,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isMe
                                          ? Colors.white70
                                          : Colors.grey,
                                    ),
                                  ),

                                  if (isMe)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 4),
                                      child: buildReadIcon(
                                        data['isRead'] ?? false,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(12),

            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: 'Tulis pesan...',
                    ),
                  ),
                ),

                IconButton(
                  onPressed: sendMessage,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
