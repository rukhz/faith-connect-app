class Reel {
  final String id;
  final String authorName;
  final String faith;
  final String text;
  final String? imageUrl;
  final int likeCount;

  Reel({
    required this.id,
    required this.authorName,
    required this.faith,
    required this.text,
    this.imageUrl,
    this.likeCount = 0,
  });
}
