import 'package:flutter/material.dart';

class LeaderAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final VoidCallback? onTap;

  const LeaderAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.onTap,
  });

  String get initials {
    final parts = name.split(" ");
    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    }
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: imageUrl == null
              ? const LinearGradient(
                  colors: [Color(0xFF89CFF0), Color(0xFF6A5ACD)],
                )
              : null,
          image: imageUrl != null
              ? DecorationImage(
                  image: NetworkImage(imageUrl!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: imageUrl == null
            ? Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
