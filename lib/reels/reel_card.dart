import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'reel_model.dart';

class ReelCard extends StatefulWidget {
  final Reel reel;
  final VoidCallback onInnerScrollStart;
  final VoidCallback onInnerScrollEnd;

  const ReelCard({
    super.key,
    required this.reel,
    required this.onInnerScrollStart,
    required this.onInnerScrollEnd,
  });

  @override
  State<ReelCard> createState() => _ReelCardState();
}

class _ReelCardState extends State<ReelCard>
    with SingleTickerProviderStateMixin {
  bool liked = false;
  bool saved = false;
  late int likeCount;

  late AnimationController _heartController;
  late Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    likeCount = widget.reel.likeCount;

    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _heartScale = Tween<double>(begin: 0.6, end: 1.2).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void toggleLike({bool fromDoubleTap = false}) {
    setState(() {
      if (!liked) {
        liked = true;
        likeCount++;
        _heartController.forward(from: 0);
      } else if (!fromDoubleTap) {
        liked = false;
        likeCount--;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: () => toggleLike(fromDoubleTap: true),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ✅ ALWAYS VISIBLE BACKGROUND
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black87,
                  Colors.black54,
                  Colors.black87,
                ],
              ),
            ),
          ),

          // 🖼 IMAGE (SMART LOADING)
          if (widget.reel.imageUrl != null)
            CachedNetworkImage(
              imageUrl: widget.reel.imageUrl!,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 200),
              placeholder: (_, __) => const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
              errorWidget: (_, __, ___) => const SizedBox(),
            ),

          Container(color: Colors.black.withOpacity(0.35)),

          // ❤️ HEART
          Center(
            child: ScaleTransition(
              scale: _heartScale,
              child: Icon(
                Icons.favorite,
                color: Colors.white
                    .withOpacity(_heartController.isAnimating ? 0.9 : 0.0),
                size: 100,
              ),
            ),
          ),

          // RIGHT ACTIONS
          Positioned(
            right: 16,
            bottom: 120,
            child: Column(
              children: [
                GestureDetector(
                  onTap: toggleLike,
                  child: Column(
                    children: [
                      Icon(
                        liked ? Icons.favorite : Icons.favorite_border,
                        color: liked ? Colors.red : Colors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 4),
                      Text('$likeCount',
                          style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.white,
                  size: 30,
                ),
              ],
            ),
          ),

          // TEXT (ALWAYS VISIBLE)
          Align(
            alignment: Alignment.bottomLeft,
            child: SafeArea(
              minimum:
                  const EdgeInsets.only(left: 16, right: 16, bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.reel.authorName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.reel.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Chip(
                    label: Text(widget.reel.faith),
                    backgroundColor: Colors.white.withOpacity(0.85),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
