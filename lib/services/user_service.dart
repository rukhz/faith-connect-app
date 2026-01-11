import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final _db = FirebaseFirestore.instance;

  // ✅ SAVE USER (SAFE MERGE)
  Future<void> saveUser(AppUser user) async {
    await _db
        .collection('users')
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  // ✅ GET USER (FIXED)
  Future<AppUser?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();

    if (!doc.exists || doc.data() == null) return null;

    return AppUser.fromMap(
      doc.id, // ✅ uid from document ID
      doc.data()!, // ✅ Firestore data
    );
  }
}
