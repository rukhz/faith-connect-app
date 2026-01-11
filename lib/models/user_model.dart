class AppUser {
  final String uid;
  final String email;
  final String role;
  final String? name;

  AppUser({
    required this.uid,
    required this.email,
    required this.role,
    this.name,
  });

  /// 🔥 What gets stored in Firestore
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      if (name != null) 'name': name,
    };
  }

  /// 🔥 What we read from Firestore
  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      email: map['email'] ?? '',
      role: map['role'] ?? '',
      name: map['name'],
    );
  }
}
