import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderChatScreen extends StatefulWidget {
  final String worshipperId;
  final String worshipperName;

  const LeaderChatScreen({
    super.key,
    required this.worshipperId,
    required this.worshipperName,
  });

  @override
  State<LeaderChatScreen> createState() => _LeaderChatScreenState();
}

class _LeaderChatScreenState extends State<LeaderChatScreen> {
  final TextEditingController messageCtrl = TextEditingController();
  String leaderName = '';

  @override
  void initState() {
    super.initState();
    _loadLeaderName();
  }

  // ✅ FIX: Load leader name from USERS collection
  Future<void> _loadLeaderName() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();

    setState(() {
      leaderName = doc.data()?['name'] ?? 'Leader';
    });
  }

  @override
  void dispose() {
    messageCtrl.dispose();
    super.dispose();
  }

  // 🔥 SEND MESSAGE + NOTIFY WORSHIPPER
  Future<void> sendMessage() async {
    final text = messageCtrl.text.trim();
    if (text.isEmpty) return;

    final leader = FirebaseAuth.instance.currentUser!;
    messageCtrl.clear();

    // 📩 SAVE MESSAGE (UNREAD FOR WORSHIPPER)
    await FirebaseFirestore.instance
        .collection('messages')
        .doc(leader.uid)
        .collection('items')
        .add({
      'senderId': leader.uid,
      'senderName': leaderName,
      'receiverId': widget.worshipperId,
      'receiverName': widget.worshipperName,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // 🔔 CREATE NOTIFICATION FOR WORSHIPPER
    await FirebaseFirestore.instance
        .collection('notifications')
        .doc(widget.worshipperId)
        .collection('items')
        .add({
      'type': 'message',
      'message': '$leaderName replied to you',
      'senderId': leader.uid,
      'senderName': leaderName,
      'senderRole': 'leader',
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }

  @override
  Widget build(BuildContext context) {
    final leaderId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.worshipperName),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('messages')
                  .doc(leaderId)
                  .collection('items')
                  .orderBy('timestamp')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                // 🔥 FILTER ONLY THIS WORSHIPPER
                final docs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return data['senderId'] == widget.worshipperId ||
                      data['receiverId'] == widget.worshipperId;
                }).toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final isMe = data['senderId'] == leaderId;

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 260),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.black : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: isMe
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['text'] ?? '',
                              style: TextStyle(
                                color: isMe ? Colors.white : Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatTime(
                                (data['timestamp'] as Timestamp?)?.toDate() ??
                                    DateTime.now(),
                              ),
                              style: TextStyle(
                                fontSize: 10,
                                color: isMe ? Colors.white70 : Colors.grey,
                              ),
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
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageCtrl,
                    decoration: InputDecoration(
                      hintText: "Reply...",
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

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final ampm = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }
}
