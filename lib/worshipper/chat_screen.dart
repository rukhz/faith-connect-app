import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/message_model.dart';

class ChatScreen extends StatefulWidget {
  final String leaderName;
  final String leaderId;
  final String? leaderAvatar;

  const ChatScreen({
    super.key,
    required this.leaderName,
    required this.leaderId,
    this.leaderAvatar,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _markMessagesAsRead();
  }

  @override
  void dispose() {
    messageCtrl.dispose();
    super.dispose();
  }

  // ✅ AUTO-MARK LEADER → WORSHIPPER MESSAGES AS READ (BATCH)
  Future<void> _markMessagesAsRead() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    final snap = await FirebaseFirestore.instance
        .collection('messages')
        .doc(widget.leaderId)
        .collection('items')
        .where('receiverId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = FirebaseFirestore.instance.batch();

    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    await batch.commit();
  }

  // 🔥 SEND MESSAGE + NOTIFICATION
  Future<void> sendMessage() async {
    final text = messageCtrl.text.trim();
    if (text.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    messageCtrl.clear();

    // 🔑 FETCH WORSHIPPER NAME
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final senderName = userDoc.data()?['name'] ?? 'Worshipper';

    // 📩 SAVE MESSAGE
    await FirebaseFirestore.instance
        .collection('messages')
        .doc(widget.leaderId)
        .collection('items')
        .add({
      'senderId': user.uid,
      'senderName': senderName,
      'receiverId': widget.leaderId,
      'receiverName': widget.leaderName,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // 🔔 NOTIFICATION FOR LEADER
    // 🔔 NOTIFICATION FOR LEADER
await FirebaseFirestore.instance
    .collection('notifications')
    .doc(widget.leaderId)
    .collection('items')
    .add({
  'type': 'message',
  'title': 'New message',
  'message': '$senderName sent you a message',
  'senderId': user.uid,
  'senderName': senderName,
  'senderRole': 'worshipper',
  'createdAt': FieldValue.serverTimestamp(),
  'isRead': false,
});

  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: widget.leaderAvatar != null
                  ? NetworkImage(widget.leaderAvatar!)
                  : null,
              child: widget.leaderAvatar == null
                  ? Text(widget.leaderName[0])
                  : null,
            ),
            const SizedBox(width: 8),
            Text(widget.leaderName),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('messages')
                  .doc(widget.leaderId)
                  .collection('items')
                  .orderBy('timestamp')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return data['senderId'] == userId ||
                      data['receiverId'] == userId;
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text("No messages yet"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;

                    final msg = Message(
                      id: docs[index].id,
                      text: data['text'] ?? '',
                      isMe: data['senderId'] == userId,
                      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ??
                          DateTime.now(),
                    );

                    return _messageBubble(msg);
                  },
                );
              },
            ),
          ),

          // ⌨️ INPUT
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageCtrl,
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 💬 MESSAGE BUBBLE
  Widget _messageBubble(Message msg) {
    return Align(
      alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 260),
        decoration: BoxDecoration(
          color: msg.isMe ? Colors.black : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment:
              msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.text,
              style: TextStyle(
                color: msg.isMe ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(msg.timestamp),
              style: TextStyle(
                fontSize: 10,
                color: msg.isMe ? Colors.white70 : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final ampm = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }
}
