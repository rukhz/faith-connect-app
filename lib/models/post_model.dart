import 'leader_model.dart';

class Post {
  final String id;
  final Leader leader;
  final String caption;
  final String imageUrl;

  bool isLiked;
  bool isSaved;
  int likeCount;

  Post({
    required this.id,
    required this.leader,
    required this.caption,
    required this.imageUrl,
    this.isLiked = false,
    this.isSaved = false,
    this.likeCount = 0,
  });
}
