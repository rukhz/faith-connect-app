import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/dummy_data.dart';
import '../models/leader_model.dart';

class ExploreTab extends StatelessWidget {
  const ExploreTab({super.key});

  // 🔹 Follow helpers (REAL leaders only)
  Future<bool> isFollowing(String leaderId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final doc = await FirebaseFirestore.instance
        .collection('followers')
        .doc(leaderId)
        .get();

    return doc.exists && doc.data()?[user.uid] == true;
  }

  Future<void> toggleFollow(String leaderId, bool follow) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref =
        FirebaseFirestore.instance.collection('followers').doc(leaderId);

    if (follow) {
      await ref.set({user.uid: true}, SetOptions(merge: true));
    } else {
      await ref.update({user.uid: FieldValue.delete()});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 🧪 DUMMY LEADERS
        const Text(
          "✨ Featured Leaders",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: leaders.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final leader = leaders[index];
              return _DummyLeaderCard(leader: leader);
            },
          ),
        ),

        const SizedBox(height: 32),

        // 🔥 REAL LEADERS
        const Text(
          "🌍 Active Leaders",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('leaders').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text("No active leaders yet");
            }

            return Column(
              children: snapshot.data!.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final leaderId = doc.id;

                return FutureBuilder<bool>(
                  future: isFollowing(leaderId),
                  builder: (context, followSnap) {
                    final following = followSnap.data ?? false;

                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          (data['name'] ?? 'L')[0],
                        ),
                      ),
                      title: Text(data['name'] ?? 'Leader'),
                      subtitle: Text(data['faith'] ?? ''),
                      trailing: TextButton(
                        onPressed: () async {
                          await toggleFollow(leaderId, !following);
                        },
                        child: Text(following ? "Following" : "Follow"),
                      ),
                    );
                  },
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

// 🧪 Dummy Leader Card (UI only)
class _DummyLeaderCard extends StatelessWidget {
  final Leader leader;
  const _DummyLeaderCard({required this.leader});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundImage: NetworkImage(leader.profileImage),
          ),
          const SizedBox(height: 8),
          Text(
            leader.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
