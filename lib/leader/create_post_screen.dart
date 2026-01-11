import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController captionCtrl = TextEditingController();
  bool loading = false;

  // 🔔 NOTIFY FOLLOWERS AFTER POST
  Future<void> notifyFollowers({
    required String leaderId,
    required String leaderName,
    required String postId,
  }) async {
    final followersDoc = await FirebaseFirestore.instance
        .collection('followers')
        .doc(leaderId)
        .get();

    if (!followersDoc.exists) return;

    final followersData = followersDoc.data();
    if (followersData == null) return;

    final batch = FirebaseFirestore.instance.batch();

    for (final worshipperId in followersData.keys) {
      final notifRef = FirebaseFirestore.instance
          .collection('notifications')
          .doc(worshipperId)
          .collection('items')
          .doc();

      batch.set(notifRef, {
        'type': 'new_post',
        'title': 'New post from $leaderName',
        'body': 'Tap to view the post',
        'senderId': leaderId,
        'senderName': leaderName,
        'targetId': postId,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    }

    await batch.commit();
  }

  Future<void> submitPost() async {
    if (captionCtrl.text.trim().isEmpty || loading) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => loading = true);

    try {
      final leaderDoc = await FirebaseFirestore.instance
          .collection('leaders')
          .doc(user.uid)
          .get();

      final leaderData = leaderDoc.data();
      final leaderName = leaderData?['name'] ?? 'Leader';

      // 🔹 CREATE POST
      final postRef = FirebaseFirestore.instance.collection('posts').doc();

      await postRef.set({
        'leaderId': user.uid,
        'leaderName': leaderName,
        'caption': captionCtrl.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'likeCount': 0,
      });

      // 🔔 CREATE NOTIFICATIONS
      await notifyFollowers(
        leaderId: user.uid,
        leaderName: leaderName,
        postId: postRef.id,
      );

      if (!mounted) return;

      captionCtrl.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Post published")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to post: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    captionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Post"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: captionCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Write your message...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: submitPost,
                    child: const Text("Post"),
                  ),
          ],
        ),
      ),
    );
  }
}
