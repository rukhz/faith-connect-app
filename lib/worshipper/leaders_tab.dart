import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/dummy_data.dart';
import '../models/leader_model.dart';
import 'leader_profile_screen.dart';

class LeadersTab extends StatefulWidget {
  const LeadersTab({super.key});

  @override
  State<LeadersTab> createState() => _LeadersTabState();
}

class _LeadersTabState extends State<LeadersTab> {
  final TextEditingController searchCtrl = TextEditingController();

  String selectedFaith = 'All';

  final List<String> faithFilters = [
    'All',
    'Hindu',
    'Muslim',
    'Christian',
    'Buddhist',
  ];

  // 🔍 FILTER FUNCTION
  bool matchesFilter(String name, String faith) {
    final query = searchCtrl.text.toLowerCase();

    final matchesSearch = query.isEmpty || name.toLowerCase().contains(query);

    final matchesFaith = selectedFaith == 'All' || faith == selectedFaith;

    return matchesSearch && matchesFaith;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Discover Leaders"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔍 SEARCH BAR
            TextField(
              controller: searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: "Search leaders...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 🧭 FAITH FILTERS
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: faithFilters.map((faith) {
                  final isSelected = selectedFaith == faith;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(faith),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() => selectedFaith = faith);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            // 🔥 ACTIVE LEADERS (REAL)
            const Text(
              "🔥 Active Leaders",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('leaders').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final docs = snapshot.data!.docs;

                final realLeaders = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return matchesFilter(
                    data['name'] ?? '',
                    data['faith'] ?? '',
                  );
                }).toList();

                if (realLeaders.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text("No leaders found"),
                  );
                }

                return Column(
                  children: realLeaders.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;

                    return _leaderCard(
                      name: data['name'] ?? 'Leader',
                      faith: data['faith'] ?? '',
                      imageUrl: data['profileImage'],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LeaderProfileScreen(
                              leader: Leader(
                                id: doc.id,
                                name: data['name'] ?? 'Leader',
                                faith: data['faith'] ?? '',
                                profileImage: data['profileImage'] ?? '',
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 24),

            // ✨ EXPLORE MORE (DUMMY)
            const Text(
              "✨ Explore More",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: ListView(
                children: leaders.where((leader) {
                  return matchesFilter(
                    leader.name,
                    leader.faith,
                  );
                }).map((leader) {
                  return _leaderCard(
                    name: leader.name,
                    faith: leader.faith,
                    imageUrl: leader.profileImage,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LeaderProfileScreen(leader: leader),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 LEADER CARD UI
  Widget _leaderCard({
    required String name,
    required String faith,
    String? imageUrl,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundImage: imageUrl != null && imageUrl.isNotEmpty
              ? NetworkImage(imageUrl)
              : null,
          child: imageUrl == null || imageUrl.isEmpty ? Text(name[0]) : null,
        ),
        title: Text(name),
        subtitle: Text(faith),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
