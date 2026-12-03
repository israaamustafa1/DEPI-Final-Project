import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:depi_final_project/features/auth/data/model/user_model.dart';

final FirebaseFirestore _firestore = FirebaseFirestore.instance;

final CollectionReference<Map<String, dynamic>> _users =
_firestore.collection('users');

final CollectionReference<Map<String, dynamic>> _requests =
_firestore.collection('friendRequests');

String getCurrentUserId() {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw Exception('You must be logged in.');
  }

  return user.uid;
}

// 1. Search users by username prefix
Future<List<UserModel>> searchUsers(String username) async {
  final query = username.trim();

  if (query.isEmpty) return [];

  final currentUserId = getCurrentUserId();

  final snapshot = await _users
      .orderBy('username')
      .startAt([query])
      .endAt(['$query\uf8ff'])
      .get();

  return snapshot.docs
      .where((doc) => doc.id != currentUserId)
      .map((doc) => UserModel.fromJson(doc.data()))
      .toList();
}

// 2. Send a friend request
Future<void> sendFriendRequest(String receiverId) async {
  final senderId = getCurrentUserId();

  if (senderId == receiverId) {
    throw Exception('You cannot add yourself.');
  }

  final receiver = await _users.doc(receiverId).get();

  if (!receiver.exists) {
    throw Exception('User not found.');
  }

  final outgoingRef = _requests.doc('${senderId}_$receiverId');
  final incomingRef = _requests.doc('${receiverId}_$senderId');

  await _firestore.runTransaction((transaction) async {
    final outgoing = await transaction.get(outgoingRef);
    final incoming = await transaction.get(incomingRef);

    if (outgoing.exists &&
        outgoing.data()?['status'] == 'accepted' ||
        incoming.exists &&
            incoming.data()?['status'] == 'accepted') {
      throw Exception('You are already friends.');
    }

    if (outgoing.exists &&
        outgoing.data()?['status'] == 'pending') {
      throw Exception('Request already sent.');
    }

    if (incoming.exists &&
        incoming.data()?['status'] == 'pending') {
      throw Exception('This user already sent you a request.');
    }

    transaction.set(outgoingRef, {
      'senderId': senderId,
      'receiverId': receiverId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  });
}

// 3. Get incoming friend requests
Future<List<UserModel>> getIncomingRequests() async {
  final uid = getCurrentUserId();

  final snapshot = await _requests
      .where('receiverId', isEqualTo: uid)
      .where('status', isEqualTo: 'pending')
      .get();

  return _getUsersFromRequests(snapshot.docs, 'senderId');
}

// Real-time incoming friend requests
Stream<List<UserModel>> watchIncomingRequests() {
  final uid = getCurrentUserId();

  return _requests
      .where('receiverId', isEqualTo: uid)
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .asyncMap(
        (snapshot) => _getUsersFromRequests(
      snapshot.docs,
      'senderId',
    ),
  );
}

// 4. Get outgoing friend requests
Future<List<UserModel>> getOutgoingRequests() async {
  final uid = getCurrentUserId();

  final snapshot = await _requests
      .where('senderId', isEqualTo: uid)
      .where('status', isEqualTo: 'pending')
      .get();

  return _getUsersFromRequests(snapshot.docs, 'receiverId');
}

// 5. Accept a friend request
Future<void> acceptFriendRequest(String senderId) async {
  final receiverId = getCurrentUserId();
  final requestRef = _requests.doc('${senderId}_$receiverId');

  await _firestore.runTransaction((transaction) async {
    final request = await transaction.get(requestRef);

    if (!request.exists) {
      throw Exception('Request not found.');
    }

    final data = request.data()!;

    if (data['receiverId'] != receiverId ||
        data['status'] != 'pending') {
      throw Exception('You cannot accept this request.');
    }

    transaction.update(requestRef, {
      'status': 'accepted',
    });
  });
}

// 6. Reject a friend request
Future<void> rejectFriendRequest(String senderId) async {
  final receiverId = getCurrentUserId();
  final requestRef = _requests.doc('${senderId}_$receiverId');

  await _firestore.runTransaction((transaction) async {
    final request = await transaction.get(requestRef);

    if (!request.exists) {
      throw Exception('Request not found.');
    }

    final data = request.data()!;

    if (data['receiverId'] != receiverId ||
        data['status'] != 'pending') {
      throw Exception('You cannot reject this request.');
    }

    transaction.update(requestRef, {
      'status': 'rejected',
    });
  });
}

// 7. Get current user's friends
Future<List<UserModel>> getFriends() async {
  final uid = getCurrentUserId();

  final sent = await _requests
      .where('senderId', isEqualTo: uid)
      .where('status', isEqualTo: 'accepted')
      .get();

  final received = await _requests
      .where('receiverId', isEqualTo: uid)
      .where('status', isEqualTo: 'accepted')
      .get();

  final friendIds = <String>{
    for (final doc in sent.docs)
      doc.data()['receiverId'] as String,
    for (final doc in received.docs)
      doc.data()['senderId'] as String,
  };

  return _getUsersByIds(friendIds);
}

// 8. Check friendship status
Future<String> getFriendshipStatus(String otherUserId) async {
  final uid = getCurrentUserId();

  if (uid == otherUserId) return 'none';

  final outgoing = await _requests.doc('${uid}_$otherUserId').get();
  final incoming = await _requests.doc('${otherUserId}_$uid').get();

  if (outgoing.data()?['status'] == 'accepted' ||
      incoming.data()?['status'] == 'accepted') {
    return 'friends';
  }

  if (outgoing.data()?['status'] == 'pending') {
    return 'request_sent';
  }

  if (incoming.data()?['status'] == 'pending') {
    return 'request_received';
  }

  return 'none';
}

// Helper: Get users from request documents
Future<List<UserModel>> _getUsersFromRequests(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> requests,
    String field,
    ) async {
  final ids = requests
      .map((doc) => doc.data()[field] as String)
      .toSet();

  return _getUsersByIds(ids);
}

// Helper: Get users by their UIDs
Future<List<UserModel>> _getUsersByIds(Set<String> ids) async {
  final result = <UserModel>[];

  for (final id in ids) {
    final doc = await _users.doc(id).get();

    if (doc.exists && doc.data() != null) {
      result.add(UserModel.fromJson(doc.data()!));
    }
  }

  return result;
}
