import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderNotificationsTab extends StatefulWidget {
  const LeaderNotificationsTab({super.key});

  @override
  State<LeaderNotificationsTab> createState() => _LeaderNotificationsTabState();
}

class _LeaderNotificationsTabState extends State<LeaderNotificationsTab> {
  @override
  void initState() {
    super.initState();
    _markNotificationsAsRead();
  }

  Future<void> _markNotificationsAsRead() async {
    final leaderId = FirebaseAuth.instance.currentUser!.uid;

    final unread = await FirebaseFirestore.instance
        .collection('notifications')
        .doc(leaderId)
        .collection('items')
        .where('isRead', isEqualTo: false)
        .get();

    for (final doc in unread.docs) {
      await doc.reference.update({'isRead': true});
    }
  }

  @override
  Widget build(BuildContext context) {
    final leaderId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .doc(leaderId)
            .collection('items')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No notifications yet.\nFollowed actions will appear here.",
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;

              return ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(data['message'] ?? 'Notification'),
                subtitle: const Text("Tap to view"),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
