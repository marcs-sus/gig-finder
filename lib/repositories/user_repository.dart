import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

/// Firestore access for the `users` collection.
class UserRepository {
  UserRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');

  /// Live stream of a user's profile document.
  Stream<UserModel?> streamUser(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : UserModel.fromMap(doc.id, data);
    });
  }

  /// One-time read of a user's profile document.
  Future<UserModel?> getUser(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    final data = doc.data();
    return data == null ? null : UserModel.fromMap(doc.id, data);
  }

  /// Creates the profile document for a newly registered user.
  Future<void> createProfile(UserModel user) async {
    await _usersRef.doc(user.uid).set(user.toCreateMap());
  }

  /// Updates the editable profile fields.
  Future<void> updateProfile(UserModel user) async {
    await _usersRef.doc(user.uid).update(user.toUpdateMap());
  }
}
