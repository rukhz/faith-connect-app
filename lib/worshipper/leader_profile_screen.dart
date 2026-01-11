import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/leader_model.dart';
import '../models/post_model.dart';
import '../data/dummy_data.dart';

class LeaderProfileScreen extends StatelessWidget {
  final Leader leader;

  const LeaderProfileScreen({super.key, required this.leader});

  bool get isRealLeader => leader.id.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(leader.name),
      ),
      body: Column(
        children: [
          // 🔹 HEADER
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundImage: leader.profileImage.isNotEmpty
                      ? NetworkImage(leader.profileImage)
                      : null,
                  child:
                      leader.profileImage.isEmpty ? Text(leader.name[0]) : null,
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leader.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      leader.faith,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(),

          // 🔥 POSTS
          Expanded(
            child: isRealLeader ? _realLeaderPosts() : _dummyLeaderPosts(),
          ),
        ],
      ),
    );
  }

  // 🔥 REAL LEADER POSTS (FIRESTORE)
  Widget _realLeaderPosts() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .where('leaderId', isEqualTo: leader.id)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No posts yet"));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return _postCard(
              caption: data['caption'] ?? '',
            );
          }).toList(),
        );
      },
    );
  }

  // 🧪 DUMMY POSTS
  Widget _dummyLeaderPosts() {
    final leaderPosts = posts.where((p) => p.leader.id == leader.id).toList();

    if (leaderPosts.isEmpty) {
      return const Center(child: Text("No posts yet"));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: leaderPosts.map((post) {
        return _postCard(
          caption: post.caption,
          imageUrl: post.imageUrl,
        );
      }).toList(),
    );
  }

  Widget _postCard({required String caption, String? imageUrl}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(caption),
            if (imageUrl != null && imageUrl.isNotEmpty) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
