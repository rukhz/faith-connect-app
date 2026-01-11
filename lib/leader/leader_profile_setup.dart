import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/auth_wrapper.dart';

class LeaderProfileSetup extends StatefulWidget {
  const LeaderProfileSetup({super.key});

  @override
  State<LeaderProfileSetup> createState() => _LeaderProfileSetupState();
}

class _LeaderProfileSetupState extends State<LeaderProfileSetup> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController faithCtrl = TextEditingController();
  final TextEditingController bioCtrl = TextEditingController();

  bool loading = false;

  Future<void> saveProfile() async {
    if (nameCtrl.text.trim().isEmpty ||
        faithCtrl.text.trim().isEmpty ||
        bioCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => loading = true);

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': nameCtrl.text.trim(),
        'faith': faithCtrl.text.trim(),
        'bio': bioCtrl.text.trim(),
        'role': 'leader',
        'email': user.email,
        'profileCompleted': true, // ✅ THE FIX
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthWrapper()),
        (_) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save profile: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Leader Profile Setup")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Your Name"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: faithCtrl,
              decoration:
                  const InputDecoration(labelText: "Faith / Denomination"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bioCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: "Short Bio"),
            ),
            const SizedBox(height: 24),
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: saveProfile,
                    child: const Text("Save & Continue"),
                  ),
          ],
        ),
      ),
    );
  }
}
