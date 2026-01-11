class Leader {
  final String id;
  final String name;
  final String faith;
  final String profileImage;

  bool isFollowed;

  Leader({
    required this.id,
    required this.name,
    required this.faith,
    required this.profileImage,
    this.isFollowed = false,
  });
}
