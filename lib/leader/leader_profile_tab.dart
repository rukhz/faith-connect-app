import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderProfileTab extends StatefulWidget {
  const LeaderProfileTab({super.key});

  @override
  State<LeaderProfileTab> createState() => _LeaderProfileTabState();
}

class _LeaderProfileTabState extends State<LeaderProfileTab> {
  bool isEditing = false;

  final nameCtrl = TextEditingController();
  final faithCtrl = TextEditingController();
  final bioCtrl = TextEditingController();

  @override
  void dispose() {
    nameCtrl.dispose();
    faithCtrl.dispose();
    bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: StreamBuilder<DocumentSnapshot>(
        stream:
            FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
        builder: (context, snapshot) {
          // 🔹 LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 🔹 ERROR
          if (snapshot.hasError) {
            return const Center(
              child: Text("Something went wrong. Please try again."),
            );
          }

          // 🔹 DOCUMENT DOES NOT EXIST
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text(
                "Profile not found.\nPlease logout and login again.",
                textAlign: TextAlign.center,
              ),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          // preload controllers only when NOT editing
          if (!isEditing) {
            nameCtrl.text = data['name'] ?? '';
            faithCtrl.text = data['faith'] ?? '';
            bioCtrl.text = data['bio'] ?? '';
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 🌟 PROFILE CARD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6A5ACD), Color(0xFF89CFF0)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _Avatar(name: nameCtrl.text),
                    const SizedBox(height: 12),

                    // NAME
                    isEditing
                        ? TextField(
                            controller: nameCtrl,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              hintText: "Your name",
                              border: InputBorder.none,
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : Text(
                            nameCtrl.text,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                    const SizedBox(height: 6),

                    // FAITH
                    isEditing
                        ? TextField(
                            controller: faithCtrl,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              hintText: "Faith / Denomination",
                              border: InputBorder.none,
                            ),
                            style: const TextStyle(color: Colors.white70),
                          )
                        : Text(
                            faithCtrl.text,
                            style: const TextStyle(color: Colors.white70),
                          ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🧾 BIO
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: isEditing
                    ? TextField(
                        controller: bioCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: "Write something about yourself...",
                          border: InputBorder.none,
                        ),
                      )
                    : Text(
                        bioCtrl.text.isEmpty
                            ? "No bio added yet."
                            : bioCtrl.text,
                        style: const TextStyle(color: Colors.black87),
                      ),
              ),

              const SizedBox(height: 24),

              // 🎯 ACTIONS
              if (isEditing)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => isEditing = false);
                        },
                        child: const Text("Cancel"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(uid)
                              .update({
                            'name': nameCtrl.text.trim(),
                            'faith': faithCtrl.text.trim(),
                            'bio': bioCtrl.text.trim(),
                          });

                          setState(() => isEditing = false);
                        },
                        child: const Text("Save"),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() => isEditing = true);
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text("Edit Profile"),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text("Logout"),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

/// 🌸 Avatar
class _Avatar extends StatelessWidget {
  final String name;
  const _Avatar({required this.name});

  String get initials {
    if (name.isEmpty) return "?";
    final parts = name.split(" ");
    return parts.length >= 2
        ? "${parts[0][0]}${parts[1][0]}".toUpperCase()
        : name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 36,
      backgroundColor: Colors.white,
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }
}
