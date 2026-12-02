import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depi_final_project/features/friends/services/friend_firestore_service.dart'
    as friends_api;

class FriendEntry {
  final String uid;
  final String username;
  const FriendEntry({required this.uid, required this.username});
}

class MockFriendsService {
  const MockFriendsService();

  Future<List<FriendEntry>> getFriends(String uid) async {
    final friends = await friends_api.getFriends();
    return friends
        .map((u) => FriendEntry(uid: u.uid, username: u.username))
        .toList();
  }
}

class MockNotificationService {
  final FirebaseFirestore _db;
  MockNotificationService(this._db);

  Future<void> createNotification({
    required String receiverId,
    required String type,
    required String message,
  }) async {
    final ref = _db.collection('notifications').doc();
    await ref.set({
      'notificationId': ref.id,
      'receiverId': receiverId,
      'type': type,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }
}

class ChallengeNotificationTypes {
  static const String started = 'challenge_started';
  static const String completed = 'challenge_completed';
}