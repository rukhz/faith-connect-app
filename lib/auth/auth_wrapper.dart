import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../worshipper/worshipper_home.dart';
import '../leader/leader_home.dart';
import '../leader/leader_profile_setup.dart';
import 'role_select_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // 🔹 Not logged in
    if (user == null) {
      return const RoleSelectScreen();
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data!.data();
        if (data == null) {
          return const RoleSelectScreen();
        }

        final userData = data as Map<String, dynamic>;
        final role = userData['role'];
        final profileCompleted = userData['profileCompleted'] == true;

        print(
          '🔥 AUTH WRAPPER ROLE: $role | profileCompleted: $profileCompleted',
        );

        if (role == 'worshipper') {
          return const WorshipperHome();
        }

        if (role == 'leader') {
          // 🟡 FIRST TIME LEADER → PROFILE SETUP
          if (!profileCompleted) {
            return const LeaderProfileSetup();
          }

          // 🟢 PROFILE DONE → LEADER HOME WITH FLOATING NAV
          return const LeaderHome();
        }

        return const RoleSelectScreen();
      },
    );
  }
}
