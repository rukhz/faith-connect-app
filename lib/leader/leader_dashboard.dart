import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'create_post_screen.dart';

class LeaderDashboard extends StatefulWidget {
  const LeaderDashboard({super.key});

  @override
  State<LeaderDashboard> createState() => _LeaderDashboardState();
}

class _LeaderDashboardState extends State<LeaderDashboard> {
  int selectedTab = 0; // 0 = Posts, 1 = Reels

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users') // ✅ SINGLE SOURCE OF TRUTH
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        // 🔄 Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ❌ Missing profile doc (should not happen after setup)
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            body: Center(
              child: Text("Profile data not found"),
            ),
          );
        }

        final leaderData = snapshot.data!.data() as Map<String, dynamic>;

        return _buildDashboard(context, leaderData, uid);
      },
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    Map<String, dynamic> leaderData,
    String uid,
  ) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Leader Dashboard"),
        elevation: 0,
      ),

      // 🔼 FAB ABOVE FLOATING NAV
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CreatePostScreen(),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🔹 PROFILE HEADER
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _LeaderAvatar(name: leaderData['name'] ?? ''),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leaderData['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      leaderData['faith'] ?? '',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 📊 LEADER STATS
          _leaderStatsRow(uid),

          const SizedBox(height: 20),

          // 🔹 POSTS / REELS TOGGLE
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                _tabButton("Posts", 0),
                _tabButton("Reels", 1),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 POSTS / REELS CONTENT
          if (selectedTab == 0)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .where('leaderId', isEqualTo: uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text("No posts yet")),
                  );
                }

                return Column(
                  children: snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return _postCard(
                      caption: data['caption'] ?? '',
                      likes: data['likeCount'] ?? 0,
                    );
                  }).toList(),
                );
              },
            )
          else
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text("Reels coming soon")),
            ),
        ],
      ),
    );
  }

  // 📊 STATS ROW
  Widget _leaderStatsRow(String leaderId) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _statItem(
            label: "Followers",
            stream: FirebaseFirestore.instance
                .collection('followers')
                .doc(leaderId)
                .snapshots()
                .map((doc) => doc.exists ? doc.data()!.length : 0),
          ),
          _statItem(
            label: "Likes",
            stream: FirebaseFirestore.instance
                .collection('posts')
                .where('leaderId', isEqualTo: leaderId)
                .snapshots()
                .map((snap) => snap.docs.fold<int>(
                      0,
                      (sum, doc) {
                        final likes = doc['likeCount'];
                        return sum +
                            (likes is int
                                ? likes
                                : (likes as num?)?.toInt() ?? 0);
                      },
                    )),
          ),
          _statItem(
            label: "Posts",
            stream: FirebaseFirestore.instance
                .collection('posts')
                .where('leaderId', isEqualTo: leaderId)
                .snapshots()
                .map((snap) => snap.docs.length),
          ),
        ],
      ),
    );
  }

  Widget _statItem({
    required String label,
    required Stream<int> stream,
  }) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        final value = snapshot.data ?? 0;
        return Column(
          children: [
            Text(
              "$value",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        );
      },
    );
  }

  Widget _tabButton(String title, int index) {
    final isActive = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? Colors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _postCard({
    required String caption,
    required int likes,
  }) {
    return Container(
      height: 110,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          Text(
            "$likes likes",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// 🌸 Avatar
class _LeaderAvatar extends StatelessWidget {
  final String name;
  const _LeaderAvatar({required this.name});

  String get initials {
    if (name.isEmpty) return "?";
    final parts = name.split(" ");
    return parts.length >= 2
        ? "${parts[0][0]}${parts[1][0]}".toUpperCase()
        : name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFF89CFF0), Color(0xFF6A5ACD)],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
