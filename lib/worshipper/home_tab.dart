import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../data/dummy_data.dart';
import '../models/post_model.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool showOnlyFollowing = false;

  final user = FirebaseAuth.instance.currentUser;

  // 🔥 CHECK FOLLOW STATUS
  Future<bool> isFollowing(String leaderId) async {
    if (user == null) return false;

    final doc = await FirebaseFirestore.instance
        .collection('followers')
        .doc(leaderId)
        .get();

    final data = doc.data();
    return data != null && data[user!.uid] == true;
  }

  // 🔥 TOGGLE FOLLOW + NOTIFICATION
  Future<void> toggleFollow(String leaderId, bool follow) async {
    if (user == null) return;

    final ref =
        FirebaseFirestore.instance.collection('followers').doc(leaderId);

    if (follow) {
      await ref.set({user!.uid: true}, SetOptions(merge: true));

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      final name = userDoc.data()?['name'] ?? 'Someone';

      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(leaderId)
          .collection('items')
          .add({
        'type': 'follow',
        'message': '$name started following you',
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    } else {
      await ref.update({user!.uid: FieldValue.delete()});
    }
  }

  // ❤️ TOGGLE LIKE (REAL)
  Future<void> toggleLike(String postId) async {
    if (user == null) return;

    final postRef = FirebaseFirestore.instance.collection('posts').doc(postId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(postRef);
      if (!snapshot.exists) return;

      final data = snapshot.data() as Map<String, dynamic>;
      final likedBy = Map<String, dynamic>.from(data['likedBy'] ?? {});
      int likeCount = data['likeCount'] ?? 0;

      if (likedBy[user!.uid] == true) {
        likedBy.remove(user!.uid);
        likeCount--;
      } else {
        likedBy[user!.uid] = true;
        likeCount++;
      }

      transaction.update(postRef, {
        'likedBy': likedBy,
        'likeCount': likeCount,
      });
    });
  }

  bool isPostLiked(Map<String, dynamic> data) {
    if (user == null) return false;
    final likedBy = data['likedBy'] as Map<String, dynamic>?;
    return likedBy != null && likedBy[user!.uid] == true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🔘 FILTERS
          Row(
            children: [
              ChoiceChip(
                label: const Text("All"),
                selected: !showOnlyFollowing,
                onSelected: (_) => setState(() => showOnlyFollowing = false),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text("Following"),
                selected: showOnlyFollowing,
                onSelected: (_) => setState(() => showOnlyFollowing = true),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Text(
            "🔥 Active Leaders",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          // ===============================
          // 🔥 REAL POSTS + ✨ EXPLORE MORE
          // ===============================
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('posts')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              final hasPosts =
                  snapshot.hasData && snapshot.data!.docs.isNotEmpty;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔥 REAL POSTS (IF ANY)
                  if (hasPosts)
                    ...snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final leaderId = data['leaderId'];

                      return FutureBuilder<bool>(
                        future: isFollowing(leaderId),
                        builder: (context, followSnap) {
                          final following = followSnap.data ?? false;

                          if (showOnlyFollowing && !following) {
                            return const SizedBox.shrink();
                          }

                          final liked = isPostLiked(data);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      child: Text(
                                        (data['leaderName'] ?? 'L')[0],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        data['leaderName'] ?? 'Leader',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          toggleFollow(leaderId, !following),
                                      child: Text(
                                        following ? "Following" : "Follow",
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(data['caption'] ?? ''),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => toggleLike(doc.id),
                                      child: Icon(
                                        liked
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color:
                                            liked ? Colors.red : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text('${data['likeCount'] ?? 0}'),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }),

                  // ===============================
                  // ✨ EXPLORE MORE (ALWAYS DUMMY)
                  // ===============================
                  const SizedBox(height: 32),
                  const Text(
                    "✨ Explore More",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  ...posts.map((post) => _dummyPostCard(post)).toList(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // 🧪 DUMMY POSTS (UNCHANGED)
  Widget _dummyPostCard(Post post) {
  return Container(
    margin: const EdgeInsets.only(bottom: 20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🖼 IMAGE (CACHED & SAFE)
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(16),
          ),
          child: CachedNetworkImage(
            imageUrl: post.imageUrl,
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(
              height: 180,
              color: Colors.grey.shade200,
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            errorWidget: (_, __, ___) => Container(
              height: 180,
              color: Colors.grey.shade200,
              child: const Center(
                child: Icon(Icons.image_not_supported),
              ),
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                post.leader.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                post.caption,
                style: const TextStyle(color: Colors.black87),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

}
