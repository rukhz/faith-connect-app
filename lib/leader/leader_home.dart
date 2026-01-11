import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'leader_dashboard.dart';
import 'leader_messages_tab.dart';
import 'leader_notifications_tab.dart';
import 'leader_profile_tab.dart';
import 'leader_profile_tab.dart';

class LeaderHome extends StatefulWidget {
  const LeaderHome({super.key});

  @override
  State<LeaderHome> createState() => _LeaderHomeState();
}

class _LeaderHomeState extends State<LeaderHome> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    LeaderDashboard(),
    LeaderMessagesTab(),
    LeaderNotificationsTab(),
    LeaderProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    print("🔥🔥 NEW LEADER HOME WITH FLOATING NAV 🔥🔥");

    final leaderId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      body: Stack(
        children: [
          _tabs[_currentIndex],
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navItem(Icons.home, 0),
                  _badgeNavItem(
                    icon: Icons.chat_bubble_outline,
                    index: 1,
                    stream: FirebaseFirestore.instance
                        .collection('messages')
                        .doc(leaderId)
                        .collection('items')
                        .where('isRead', isEqualTo: false)
                        .snapshots()
                        .map((s) => s.docs.length),
                  ),
                  _badgeNavItem(
                    icon: Icons.notifications_none,
                    index: 2,
                    stream: FirebaseFirestore.instance
                        .collection('notifications')
                        .doc(leaderId)
                        .collection('items')
                        .where('isRead', isEqualTo: false)
                        .snapshots()
                        .map((s) => s.docs.length),
                  ),
                  _navItem(Icons.person_outline, 3),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, int index) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Icon(
        icon,
        color: active ? Colors.white : Colors.grey,
        size: 26,
      ),
    );
  }

  Widget _badgeNavItem({
    required IconData icon,
    required int index,
    required Stream<int> stream,
  }) {
    final active = _currentIndex == index;

    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;

        return GestureDetector(
          onTap: () => setState(() => _currentIndex = index),
          child: Stack(
            children: [
              Icon(
                icon,
                color: active ? Colors.white : Colors.grey,
                size: 26,
              ),
              if (count > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
