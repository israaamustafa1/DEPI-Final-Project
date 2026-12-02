
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depi_final_project/features/auth/data/model/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<void> createUser(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(user.toJson());
    } on FirebaseException {
      rethrow;
    }
  }

  Future<UserModel> getCurrentUser() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .get();

    if (!doc.exists || doc.data() == null) {
      throw Exception('User data not found');
    }

    return UserModel.fromJson(doc.data()!);
  }
}
