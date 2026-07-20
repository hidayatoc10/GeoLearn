import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/models/chat_model.dart';
import 'package:golearn/app/widgets/shimmer/chat_shimmer.dart';
import 'package:intl/intl.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class ChatGuruView extends StatefulWidget {
  final String teacherId;
  final String teacherName;

  const ChatGuruView({
    super.key,
    required this.teacherId,
    required this.teacherName,
  });

  @override
  State<ChatGuruView> createState() => _ChatGuruViewState();
}

class _ChatGuruViewState extends State<ChatGuruView> {
  final TextEditingController messageController = TextEditingController();
  bool canEditMessage(Timestamp? timestamp) {
    if (timestamp == null) return false;

    final createdAt = timestamp.toDate();

    return DateTime.now().difference(createdAt).inHours < 3;
  }

  bool canDeleteForEveryone(Timestamp? timestamp) {
    if (timestamp == null) return false;

    final createdAt = timestamp.toDate();

    return DateTime.now().difference(createdAt).inDays < 14;
  }

  Future<void> editMessage(String messageId, String oldMessage) async {
    final controller = TextEditingController(text: oldMessage);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),

                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Edit Pesan",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade900,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: controller,
                      autofocus: true,
                      maxLines: 5,
                      minLines: 3,
                      style: const TextStyle(fontFamily: 'Poppins'),
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan...',
                        hintStyle: const TextStyle(fontFamily: 'Poppins'),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text(
                              'Batal',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0047C7), Color(0xFF033287)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () async {
                                final newMessage = controller.text.trim();

                                if (newMessage.isEmpty) return;

                                Navigator.pop(context);

                                await FirebaseFirestore.instance
                                    .collection('chat_rooms')
                                    .doc(roomId)
                                    .collection('messages')
                                    .doc(messageId)
                                    .update({
                                      'message': newMessage,
                                      'isEdited': true,
                                      'editedAt': FieldValue.serverTimestamp(),
                                    });
                              },
                              child: const Text(
                                'Simpan',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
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

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> deleteForEveryone(String messageId) async {
    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(roomId)
        .collection('messages')
        .doc(messageId)
        .update({'deletedForEveryone': true, 'message': 'Pesan telah dihapus'});
  }

  String formatDate(DateTime date) {
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return "Hari Ini";
    }

    return DateFormat('dd/MM/yyyy').format(date);
  }

  String? roomId;
  String teacherName = '';
  String schoolName = '';
  String photoUrl = '';

  bool isLoadingTeacher = true;
  bool isLoading = true;
  Future<void> markAsRead() async {
    if (roomId == null) return;

    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(roomId)
        .update({'studentUnread': 0});

    final unreadMessages = await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(roomId)
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .where('senderId', isEqualTo: widget.teacherId)
        .get();

    for (final doc in unreadMessages.docs) {
      await doc.reference.update({
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> initRoom() async {
    final studentId = FirebaseAuth.instance.currentUser!.uid;

    final query = await FirebaseFirestore.instance
        .collection('chat_rooms')
        .where('studentId', isEqualTo: studentId)
        .where('teacherId', isEqualTo: widget.teacherId)
        .get();

    if (query.docs.isNotEmpty) {
      roomId = query.docs.first.id;
      await markAsRead();
    } else {
      final room = await FirebaseFirestore.instance
          .collection('chat_rooms')
          .add({
            'studentId': studentId,
            'teacherId': widget.teacherId,
            'lastMessage': '',
            'lastMessageTime': FieldValue.serverTimestamp(),
            'teacherUnread': 0,
            'studentUnread': 0,
          });

      roomId = room.id;
    }

    await markAsRead();

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> loadTeacherData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.teacherId)
          .get();

      if (!doc.exists) return;

      final data = doc.data()!;

      final npsn = data['npsn'].toString();

      final school = await getSchoolName(npsn);

      if (mounted) {
        setState(() {
          teacherName = data['name'] ?? '-';
          photoUrl = data['photoUrl'] ?? '';
          schoolName = school;
          isLoadingTeacher = false;
        });
      }
    } catch (e) {
      print("ERROR LOAD TEACHER: $e");

      if (mounted) {
        setState(() {
          isLoadingTeacher = false;
        });
      }
    }
  }

  Future<void> sendMessage() async {
    if (messageController.text.trim().isEmpty) {
      return;
    }

    if (roomId == null) {
      return;
    }

    final uid = FirebaseAuth.instance.currentUser!.uid;

    final text = messageController.text.trim();

    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(roomId)
        .collection('messages')
        .add({
          'senderId': uid,
          'message': text,
          'createdAt': FieldValue.serverTimestamp(),
          'isRead': false,
          'readAt': null,
        });

    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(roomId)
        .update({
          'lastMessage': messageController.text.trim(),

          'lastMessageTime': FieldValue.serverTimestamp(),

          'lastSenderId': uid,

          'teacherUnread': FieldValue.increment(1),
        });

    messageController.clear();
  }

  @override
  void initState() {
    super.initState();

    initRoom();
    loadTeacherData();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  void showMessageOptions(String messageId, Map<String, dynamic> data) {
    final timestamp = data['createdAt'] as Timestamp?;

    final canEdit = canEditMessage(timestamp);
    final canDelete = canDeleteForEveryone(timestamp);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag Handle
                  Container(
                    width: 50,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),

                  Text(
                    "Opsi Pesan",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade900,
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (canEdit)
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pop(context);

                        editMessage(messageId, data['message'] ?? '');
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 4,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              child: const Icon(
                                Icons.edit_rounded,
                                color: Colors.blue,
                              ),
                            ),

                            const SizedBox(width: 14),

                            const Expanded(
                              child: Text(
                                "Edit Pesan",
                                style: TextStyle(
                                  fontFamily: "Poppins",
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (canDelete)
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pop(context);

                        showDeleteConfirmation(messageId);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 4,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.red.withOpacity(0.1),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.red,
                              ),
                            ),

                            const SizedBox(width: 14),

                            const Expanded(
                              child: Text(
                                "Hapus Untuk Semua Orang",
                                style: TextStyle(
                                  fontFamily: "Poppins",
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.red,
                                ),
                              ),
                            ),

                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> showDeleteConfirmation(String messageId) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Hapus Pesan?',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
          content: const Text(
            'Pesan ini akan dihapus untuk semua orang dan tidak dapat dikembalikan.',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Batal',
                style: TextStyle(fontFamily: 'Poppins', color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Hapus',
                style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (result == true) {
      deleteForEveryone(messageId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0A2A7A),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        titleSpacing: 0,

        title: Row(
          children: [
            isLoadingTeacher
                ? Shimmer(
                    color: Colors.grey.shade300,
                    direction: ShimmerDirection.fromLBRT(),
                    child: const CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white,
                    ),
                  )
                : CircleAvatar(
                    radius: 24,
                    backgroundImage: photoUrl.isNotEmpty
                        ? NetworkImage(photoUrl)
                        : null,
                    child: photoUrl.isEmpty
                        ? Text(
                            teacherName.isNotEmpty
                                ? teacherName[0].toUpperCase()
                                : "G",
                          )
                        : null,
                  ),

            const SizedBox(width: 12),

            Expanded(
              child: isLoadingTeacher
                  ? Shimmer(
                      color: Colors.grey.shade300,
                      direction: ShimmerDirection.fromLBRT(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 120,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Container(
                            width: 180,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          teacherName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: "Poppins",
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0A2A7A),
                          ),
                        ),

                        const SizedBox(height: 2),

                        Text(
                          schoolName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: "Poppins",
                            fontSize: 11,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Image.asset('lib/assets/images/logo_1.png', width: 32),
          ),
        ],
      ),

      body: isLoading
          ? const ChatLoadingShimmer()
          : Column(
              children: [
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('chat_rooms')
                        .doc(roomId)
                        .collection('messages')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),

                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: ChatLoadingShimmer());
                      }

                      final messages = snapshot.data!.docs;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        markAsRead();
                      });
                      return ListView.builder(
                        reverse: true,

                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),

                        itemCount: messages.length,

                        itemBuilder: (context, index) {
                          final data =
                              messages[index].data() as Map<String, dynamic>;

                          final isMe =
                              data['senderId'] ==
                              FirebaseAuth.instance.currentUser!.uid;
                          final current = data['createdAt'] as Timestamp?;

                          DateTime? currentDate = current?.toDate();

                          bool showDate = false;

                          if (currentDate != null) {
                            if (index == messages.length - 1) {
                              showDate = true;
                            } else {
                              final previousData =
                                  messages[index + 1].data()
                                      as Map<String, dynamic>;

                              final previousTimestamp =
                                  previousData['createdAt'] as Timestamp?;

                              if (previousTimestamp != null) {
                                final previousDate = previousTimestamp.toDate();

                                showDate =
                                    currentDate.day != previousDate.day ||
                                    currentDate.month != previousDate.month ||
                                    currentDate.year != previousDate.year;
                              }
                            }
                          }
                          return Column(
                            children: [
                              if (showDate)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade300,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        formatDate(currentDate!),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              GestureDetector(
                                onLongPress:
                                    isMe && data['deletedForEveryone'] != true
                                    ? () {
                                        showMessageOptions(
                                          messages[index].id,
                                          data,
                                        );
                                      }
                                    : null,
                                child: Align(
                                  alignment: isMe
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,

                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),

                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),

                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width *
                                          .75,
                                    ),

                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: isMe
                                            ? [
                                                Color(0xFF0047C7),
                                                Color(0xFF033287),
                                              ]
                                            : [
                                                Color(0xFFD1D5DB),
                                                Color(0xFFE5E7EB),
                                              ],
                                      ),

                                      borderRadius: BorderRadius.only(
                                        topLeft: const Radius.circular(18),
                                        topRight: const Radius.circular(18),
                                        bottomLeft: Radius.circular(
                                          isMe ? 18 : 4,
                                        ),
                                        bottomRight: Radius.circular(
                                          isMe ? 4 : 18,
                                        ),
                                      ),
                                    ),

                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ExpandableMessage(
                                          isMe: isMe,
                                          isDeleted:
                                              data['deletedForEveryone'] ==
                                              true,
                                          text:
                                              data['deletedForEveryone'] == true
                                              ? 'Pesan telah dihapus'
                                              : data['message'] ?? '',
                                        ),

                                        const SizedBox(height: 4),

                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (data['isEdited'] == true)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 4,
                                                ),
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
                                              data['createdAt'] != null
                                                  ? DateFormat('HH:mm').format(
                                                      (data['createdAt']
                                                              as Timestamp)
                                                          .toDate(),
                                                    )
                                                  : '',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: isMe
                                                    ? Colors.white70
                                                    : Colors.grey,
                                              ),
                                            ),

                                            if (isMe) const SizedBox(width: 4),

                                            if (isMe)
                                              Icon(
                                                Icons.done_all,
                                                size: 15,
                                                color: data['isRead'] == true
                                                    ? Colors.blue
                                                    : Colors.grey.shade400,
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),

                SafeArea(
                  top: false,

                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),

                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                    ),

                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: messageController,
                            minLines: 1,
                            maxLines: 5,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: "Tulis pesan...",
                              filled: true,
                              fillColor: const Color(0xFFF4F6F8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(28),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: sendMessage,
                            icon: const Icon(
                              Icons.send_rounded,
                              color: Color(0xFF0A2A7A),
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

class ExpandableMessage extends StatefulWidget {
  final String text;
  final bool isMe;
  final bool isDeleted;
  const ExpandableMessage({
    super.key,
    required this.text,
    required this.isMe,
    required this.isDeleted,
  });

  @override
  State<ExpandableMessage> createState() => _ExpandableMessageState();
}

class _ExpandableMessageState extends State<ExpandableMessage> {
  bool expanded = false;
  bool isMe = false;
  @override
  Widget build(BuildContext context) {
    const maxChars = 180;

    final isLong = widget.text.length > maxChars;

    final displayText = !expanded && isLong
        ? '${widget.text.substring(0, maxChars)}...'
        : widget.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayText,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontStyle: widget.isDeleted ? FontStyle.italic : FontStyle.normal,
            color: widget.isDeleted
                ? (widget.isMe ? Colors.white70 : Colors.grey.shade700)
                : (widget.isMe ? Colors.white : Colors.black),
          ),
        ),

        if (isLong && !widget.isDeleted)
          GestureDetector(
            onTap: () {
              setState(() {
                expanded = !expanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                expanded ? 'Sembunyikan' : 'Lihat selengkapnya',
                style: TextStyle(
                  color: widget.isMe ? Colors.white70 : Colors.blue,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
