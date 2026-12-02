import 'package:cloud_firestore/cloud_firestore.dart';

class FriendEntry {
  final String uid;
  final String username;
  const FriendEntry({required this.uid, required this.username});
}

class MockFriendsService {
  const MockFriendsService();

  Future<List<FriendEntry>> getFriends(String uid) async {
    return const [
      FriendEntry(uid: 'mock_uid_soha', username: 'soheila'),
      FriendEntry(uid: 'mock_uid_nagwa', username: 'nagwa'),
      FriendEntry(uid: 'mock_uid_esraa', username: 'esraa'),
      FriendEntry(uid: 'mock_uid_maram', username: 'maram'),
    ];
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
