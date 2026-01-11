import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import 'reel_card.dart';

class ReelsTab extends StatefulWidget {
  const ReelsTab({super.key});

  @override
  State<ReelsTab> createState() => _ReelsTabState();
}

class _ReelsTabState extends State<ReelsTab>
    with AutomaticKeepAliveClientMixin {
  bool lockPageScroll = false;
  String selectedFaith = 'All';

  late List filteredReels;

  final List<String> faithFilters = [
    'All',
    'Islam',
    'Christianity',
    'Judaism',
    'Buddhism',
    'Spiritual',
  ];

  @override
  void initState() {
    super.initState();
    filteredReels = dummyReels;

    // 🔥 PRELOAD FIRST TWO REELS
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (filteredReels.isNotEmpty) {
        _precacheReel(0);
        if (filteredReels.length > 1) _precacheReel(1);
      }
    });
  }

  void _precacheReel(int index) {
    final imageUrl = filteredReels[index].imageUrl;
    if (imageUrl != null) {
      precacheImage(NetworkImage(imageUrl), context);
    }
  }

  void _applyFilter(String faith) {
    setState(() {
      selectedFaith = faith;
      filteredReels = faith == 'All'
          ? dummyReels
          : dummyReels.where((r) => r.faith == faith).toList();
    });

    // 🔥 PRELOAD AFTER FILTER CHANGE
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (filteredReels.isNotEmpty) {
        _precacheReel(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      body: Column(
        children: [
          // 🔹 FILTER BAR
          SafeArea(
            bottom: false,
            child: SizedBox(
              height: 56,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: faithFilters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final faith = faithFilters[index];
                  final selected = selectedFaith == faith;

                  return ChoiceChip(
                    label: Text(faith),
                    selected: selected,
                    onSelected: (_) => _applyFilter(faith),
                  );
                },
              ),
            ),
          ),

          // 🔹 REELS
          Expanded(
            child: PageView.builder(
              scrollDirection: Axis.vertical,
              physics: lockPageScroll
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              itemCount: filteredReels.length,
              itemBuilder: (context, index) {
                // 🔥 PRELOAD NEXT REEL (INSTANT SWIPE)
                if (index + 1 < filteredReels.length) {
                  _precacheReel(index + 1);
                }

                return ReelCard(
                  reel: filteredReels[index],
                  onInnerScrollStart: () {
                    setState(() => lockPageScroll = true);
                  },
                  onInnerScrollEnd: () {
                    setState(() => lockPageScroll = false);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
