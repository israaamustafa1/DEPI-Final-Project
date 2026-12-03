
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depi_final_project/features/auth/data/model/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createUser(UserModel user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        ...user.toJson(),
        'usernameLowercase': user.username.trim().toLowerCase(),
      });
    } on FirebaseException {
      rethrow;
    }
  }

  Future<UserModel> getCurrentUser() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      throw Exception('No user is currently logged in.');
    }

    final doc = await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .get();

    if (!doc.exists || doc.data() == null) {
      throw Exception('User data not found');
    }

    return UserModel.fromJson(doc.data()!);
  }

  Future<bool> isUsernameAvailable({
    required String username,
    String? currentUid,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();

    final users = await _firestore.collection('users').get();

    for (final doc in users.docs) {
      if (currentUid != null && doc.id == currentUid) {
        continue;
      }

      final data = doc.data();

      final existingUsername =
      (data['usernameLowercase'] ?? data['username'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      if (existingUsername == normalizedUsername) {
        return false;
      }
    }

    return true;
  }

  Future<void> updateUserProfile({
    required String uid,
    required String username,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'username': username.trim(),
        'usernameLowercase': username.trim().toLowerCase(),
      });
    } on FirebaseException {
      rethrow;
    }
  }
}
