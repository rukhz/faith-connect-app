import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/dummy_data.dart';
import 'chat_screen.dart';

class MessagesTab extends StatelessWidget {
  const MessagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Messages")),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          // ===============================
          // 🧪 DUMMY CHATS (UNCHANGED)
          // ===============================
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              "✨ Recent Chats",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          ...leaders.map((leader) {
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: NetworkImage(leader.profileImage),
              ),
              title: Text(leader.name),
              subtitle: const Text("Tap to chat"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      leaderId: leader.id,
                      leaderName:
                          leader.name.isNotEmpty ? leader.name : 'Leader',
                      leaderAvatar: leader.profileImage.isNotEmpty
                          ? leader.profileImage
                          : null,
                    ),
                  ),
                );
              },
            );
          }).toList(),

          const SizedBox(height: 24),

          // ===============================
          // ⭐ LEADERS YOU FOLLOW (NEW)
          // ===============================
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              "⭐ Leaders You Follow",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          if (user != null)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('followers')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  );
                }

                final leaderDocs = snapshot.data!.docs;

                return Column(
                  children: leaderDocs.map((leaderDoc) {
                    final leaderId = leaderDoc.id;

                    return FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('followers')
                          .doc(leaderId)
                          .collection('items')
                          .doc(user.uid)
                          .get(),
                      builder: (context, followSnap) {
                        if (!followSnap.hasData || !followSnap.data!.exists) {
                          return const SizedBox.shrink();
                        }

                        return FutureBuilder<DocumentSnapshot>(
                          future: FirebaseFirestore.instance
                              .collection('users')
                              .doc(leaderId)
                              .get(),
                          builder: (context, userSnap) {
                            if (!userSnap.hasData) {
                              return const SizedBox.shrink();
                            }

                            final data =
                                userSnap.data!.data() as Map<String, dynamic>?;

                            if (data == null) {
                              return const SizedBox.shrink();
                            }

                            final leaderName = data['name'] ?? 'Leader';

                            return ListTile(
                              leading: CircleAvatar(
                                child: Text(
                                  leaderName.isNotEmpty
                                      ? leaderName[0].toUpperCase()
                                      : 'L',
                                ),
                              ),
                              title: Text(leaderName),
                              subtitle: const Text("Tap to start chat"),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      leaderId: leaderId,
                                      leaderName: leaderName,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  }).toList(),
                );
              },
            ),

          const SizedBox(height: 24),

          // ===============================
          // 🔥 REAL CONVERSATIONS (UNCHANGED)
          // ===============================
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              "🔥 Messages",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          if (user == null)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text("Login required to see messages"),
            )
          else
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collectionGroup('items')
                  .where('receiverId', isEqualTo: user.uid)
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  );
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text("No messages yet"),
                  );
                }

                final Map<String, Map<String, dynamic>> conversations = {};

                for (var doc in docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final leaderId = data['senderId'];

                  if (!conversations.containsKey(leaderId)) {
                    conversations[leaderId] = data;
                  }
                }

                return Column(
                  children: conversations.entries.map((entry) {
                    final convo = entry.value;

                    final leaderId = entry.key;
                    final leaderName = convo['senderName'] ?? 'Leader';
                    final lastMessage = convo['text'] ?? '';

                    final isUnread = convo['isRead'] == false &&
                        convo['receiverId'] == user.uid;

                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          leaderName.isNotEmpty
                              ? leaderName[0].toUpperCase()
                              : 'L',
                        ),
                      ),
                      title: Text(
                        leaderName,
                        style: TextStyle(
                          fontWeight:
                              isUnread ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: isUnread
                          ? Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                      onTap: () {
                        FirebaseFirestore.instance
                            .collectionGroup('items')
                            .where('senderId', isEqualTo: leaderId)
                            .where('receiverId', isEqualTo: user.uid)
                            .where('isRead', isEqualTo: false)
                            .get()
                            .then((snap) {
                          for (var d in snap.docs) {
                            d.reference.update({'isRead': true});
                          }
                        });

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              leaderId: leaderId,
                              leaderName: leaderName,
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}
