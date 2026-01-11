import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'view_post_screen.dart';
import 'chat_screen.dart';

class NotificationsTab extends StatelessWidget {
  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text("Please login"));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .doc(user.uid)
            .collection('items')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _emptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final type = data['type'];
              final isRead = data['isRead'] ?? false;
              final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

              return ListTile(
                leading: Icon(
                  type == 'message'
                      ? Icons.chat_bubble_outline
                      : Icons.notifications,
                  color: isRead ? Colors.grey : Colors.blue,
                ),
                title: Text(
                  _getTitle(data, createdAt),
                  style: TextStyle(
                    fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
                onTap: () async {
                  // ✅ MARK NOTIFICATION AS READ
                  await doc.reference.update({'isRead': true});

                  // ✅ MESSAGE → OPEN CHAT
                  if (type == 'message') {
                    final senderId = data['senderId'];
                    final senderName = data['senderName'];

                    if (senderId == null || senderName == null) {
                      debugPrint('⚠️ Missing sender info in notification');
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          leaderId: senderId,
                          leaderName: senderName,
                        ),
                      ),
                    );
                    return;
                  }

                  // ✅ POST NAVIGATION (UNCHANGED)
                  if (type == 'new_post' && data['targetId'] != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ViewPostScreen(postId: data['targetId']),
                      ),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }

  String _getTitle(Map<String, dynamic> data, DateTime? time) {
    final formattedTime = time != null ? ' • ${_formatTime(time)}' : '';

    if (data['type'] == 'message') {
      return '${data['message'] ?? 'New message'}$formattedTime';
    }

    return '${data['title'] ?? 'Notification'}$formattedTime';
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final ampm = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.notifications_none, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "You’re all caught up 🙏",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Follow leaders or chat with them to receive notifications.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
