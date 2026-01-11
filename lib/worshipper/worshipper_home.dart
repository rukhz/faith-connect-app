import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_tab.dart';
import 'leaders_tab.dart';
import '../reels/reels_tab.dart';
import 'messages_tab.dart';
import 'notifications_tab.dart';

class WorshipperHome extends StatefulWidget {
  const WorshipperHome({super.key});

  @override
  State<WorshipperHome> createState() => _WorshipperHomeState();
}

class _WorshipperHomeState extends State<WorshipperHome> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    HomeTab(),
    LeadersTab(),
    ReelsTab(),
    MessagesTab(),
    NotificationsTab(),
  ];

  final User? user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex == 2) {
          setState(() => _currentIndex = 0);
          return false;
        }
        return true;
      },
      child: Scaffold(
        body: Stack(
          children: [
            _tabs[_currentIndex],
            if (_currentIndex != 2)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _navItem(Icons.home, 0),
                      _navItem(Icons.search, 1),
                      _navItem(Icons.play_circle_outline, 2),

                      // 💬 CHAT BADGE (MESSAGE NOTIFICATIONS ONLY)
                      _badgeNavItem(
                        icon: Icons.chat_bubble_outline,
                        index: 3,
                        stream: _unreadMessageNotificationsStream(),
                      ),

                      // 🔔 ALL NOTIFICATIONS BADGE
                      _badgeNavItem(
                        icon: Icons.notifications_none,
                        index: 4,
                        stream: _notificationsUnreadStream(),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 🔴 ALL UNREAD NOTIFICATIONS
  Stream<int> _notificationsUnreadStream() {
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('notifications')
        .doc(user!.uid)
        .collection('items')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  // 💬 UNREAD MESSAGE NOTIFICATIONS ONLY
  Stream<int> _unreadMessageNotificationsStream() {
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('notifications')
        .doc(user!.uid)
        .collection('items')
        .where('type', isEqualTo: 'message')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  Widget _navItem(IconData icon, int index) {
    final bool active = _currentIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Icon(
        icon,
        color: active ? Colors.white : Colors.grey,
        size: 26,
      ),
    );
  }

  // 🔔 NAV ITEM WITH BADGE (STABLE)
  Widget _badgeNavItem({
    required IconData icon,
    required int index,
    required Stream<int> stream,
  }) {
    final bool active = _currentIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: StreamBuilder<int>(
        stream: stream,
        builder: (context, snapshot) {
          final count = snapshot.data ?? 0;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                icon,
                color: active ? Colors.white : Colors.grey,
                size: 26,
              ),
              if (count > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
