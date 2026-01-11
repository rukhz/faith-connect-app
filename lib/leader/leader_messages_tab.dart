import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'leader_chat_screen.dart';

class LeaderMessagesTab extends StatelessWidget {
  const LeaderMessagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final leaderId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Messages")),
      body: FutureBuilder<List<_ConversationItem>>(
        future: _loadConversations(leaderId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text("No conversations yet"));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final item = items[index];

              return ListTile(
                leading: CircleAvatar(
                  child: Text(item.name[0].toUpperCase()),
                ),
                title: Text(
                  item.name,
                  style: TextStyle(
                    fontWeight:
                        item.hasUnread ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  item.lastMessage ?? "Tap to start a conversation",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: item.hasUnread
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
                onTap: () async {
                  // 🔓 MARK WORSHIPPER → LEADER MESSAGES AS READ
                  final snap = await FirebaseFirestore.instance
                      .collection('messages')
                      .doc(leaderId)
                      .collection('items')
                      .where('senderId', isEqualTo: item.userId)
                      .where('isRead', isEqualTo: false)
                      .get();

                  for (var d in snap.docs) {
                    d.reference.update({'isRead': true});
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LeaderChatScreen(
                        worshipperId: item.userId,
                        worshipperName: item.name,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  /// 🔥 LOAD + MERGE FOLLOWERS + EXISTING CHATS
  Future<List<_ConversationItem>> _loadConversations(String leaderId) async {
    final Map<String, _ConversationItem> map = {};

    // 1️⃣ LOAD FOLLOWERS
    final followersSnap = await FirebaseFirestore.instance
        .collection('followers')
        .doc(leaderId)
        .collection('items')
        .get();

    for (final doc in followersSnap.docs) {
      final data = doc.data();
      map[doc.id] = _ConversationItem(
        userId: doc.id,
        name: data['name'] ?? 'Worshipper',
      );
    }

    // 2️⃣ LOAD MESSAGES
    final messagesSnap = await FirebaseFirestore.instance
        .collection('messages')
        .doc(leaderId)
        .collection('items')
        .orderBy('timestamp', descending: true)
        .get();

    for (final doc in messagesSnap.docs) {
      final data = doc.data();
      final senderId = data['senderId'];
      final receiverId = data['receiverId'];

      final worshipperId = senderId == leaderId ? receiverId : senderId;

      map[worshipperId] = _ConversationItem(
        userId: worshipperId,
        name: senderId == leaderId ? data['receiverName'] : data['senderName'],
        lastMessage: data['text'],
        hasUnread: data['isRead'] == false && data['receiverId'] == leaderId,
      );
    }

    return map.values.toList();
  }
}

/// 🧠 INTERNAL MODEL (UI ONLY)
class _ConversationItem {
  final String userId;
  final String name;
  final String? lastMessage;
  final bool hasUnread;

  _ConversationItem({
    required this.userId,
    required this.name,
    this.lastMessage,
    this.hasUnread = false,
  });
}
