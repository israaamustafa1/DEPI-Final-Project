import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/challenge.dart';
import 'challenge_stubs.dart';

class ChallengeService {
  final FirebaseFirestore _db;
  final MockNotificationService _notifications;

  ChallengeService({
    FirebaseFirestore? firestore,
    MockNotificationService? notificationService,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _notifications =
           notificationService ??
           MockNotificationService(firestore ?? FirebaseFirestore.instance);
  CollectionReference<Map<String, dynamic>> get _challenges =>
      _db.collection('challenges');

  Future<Challenge> createChallenge({
    required String creatorId,
    required String opponentId,
    required Future<bool> Function(String opponentId) isFriend,
  }) async {
    if (creatorId == opponentId) {
      throw ArgumentError('Cannot challenge yourself.');
    }
    if (!await isFriend(opponentId)) {
      throw StateError('Opponent must be an existing friend.');
    }

    final now = DateTime.now();
    final docId = Challenge.docIdFor(creatorId, opponentId);
    final ref = _challenges.doc(docId);

    final created = await _db.runTransaction<Challenge>((txn) async {
      final snap = await txn.get(ref);
      if (snap.exists) {
        final existing = Challenge.fromDoc(snap);
        if (existing.isActive && !existing.isExpired(now)) {
          throw StateError(
            'An active challenge already exists between you two.',
          );
        }
        throw StateError(
          'A challenge between you two already exists in history. Reuse is disabled in the MVP.',
        );
      }

      final challenge = Challenge(
        challengeId: docId,
        creatorId: creatorId,
        opponentId: opponentId,
        creatorXP: 0,
        opponentXP: 0,
        startDate: now,
        endDate: now.add(Challenge.duration),
        status: ChallengeStatus.active,
        winnerId: null,
      );
      txn.set(ref, challenge.toMap());
      return challenge;
    });

    await _notifications.createNotification(
      receiverId: opponentId,
      type: ChallengeNotificationTypes.started,
      message: 'You have been challenged! A 3-day XP challenge just started.',
    );

    return created;
  }

  Stream<List<Challenge>> getActiveChallenges(String uid) {
    Query<Map<String, dynamic>> base() =>
        _challenges.where('status', isEqualTo: 'active');

    final asCreator = base().where('creatorId', isEqualTo: uid).snapshots();
    final asOpponent = base().where('opponentId', isEqualTo: uid).snapshots();

    List<Challenge> latestCreator = const [];
    List<Challenge> latestOpponent = const [];

    return asCreator.asyncExpand((cSnap) {
      latestCreator = cSnap.docs.map(Challenge.fromDoc).toList();
      return asOpponent.map((oSnap) {
        latestOpponent = oSnap.docs.map(Challenge.fromDoc).toList();
        final merged = <String, Challenge>{
          for (final c in latestCreator) c.challengeId: c,
          for (final c in latestOpponent) c.challengeId: c,
        }.values.toList()..sort((a, b) => b.startDate.compareTo(a.startDate));
        return merged;
      });
    });
  }

  Future<List<Challenge>> getChallengesForCompletionOnce({
    required String uid,
    required DateTime earnedAt,
  }) async {
    final creatorSnapshot = await _challenges
        .where('creatorId', isEqualTo: uid)
        .get();

    final opponentSnapshot = await _challenges
        .where('opponentId', isEqualTo: uid)
        .get();

    final challengesById = <String, Challenge>{
      for (final doc in creatorSnapshot.docs) doc.id: Challenge.fromDoc(doc),
      for (final doc in opponentSnapshot.docs) doc.id: Challenge.fromDoc(doc),
    };

    final eligibleChallenges =
        challengesById.values
            .where((challenge) => challenge.isWithinWindow(earnedAt))
            .toList()
          ..sort((a, b) => b.startDate.compareTo(a.startDate));

    return eligibleChallenges;
  }

  Stream<Challenge?> watchChallenge(String challengeId) {
    return _challenges
        .doc(challengeId)
        .snapshots()
        .map((snap) => snap.exists ? Challenge.fromDoc(snap) : null);
  }

  Future<bool> updateChallengeXP({
    required String challengeId,
    required String userId,
    required int xpAmount,
    required DateTime earnedAt,
    String? eventId,
  }) async {
    if (xpAmount <= 0) return false;

    final ref = _challenges.doc(challengeId);

    return _db.runTransaction<bool>((txn) async {
      final snap = await txn.get(ref);

      if (!snap.exists) {
        throw StateError('Challenge not found.');
      }

      final c = Challenge.fromDoc(snap);

      if (!c.involvesUser(userId)) {
        throw StateError('User is not a participant in this challenge.');
      }

      if (!c.isWithinWindow(earnedAt)) {
        return false;
      }

      if (eventId != null && c.appliedEventIds.contains(eventId)) {
        return false;
      }

      if (!c.isActive && !c.isCompleted) {
        return false;
      }

      final isCreator = userId == c.creatorId;

      final field = isCreator ? 'creatorXP' : 'opponentXP';

      final nextCreatorXP = c.creatorXP + (isCreator ? xpAmount : 0);

      final nextOpponentXP = c.opponentXP + (isCreator ? 0 : xpAmount);

      final update = <String, dynamic>{field: FieldValue.increment(xpAmount)};

      if (eventId != null) {
        update['appliedEventIds'] = FieldValue.arrayUnion([eventId]);
      }

      if (c.isCompleted) {
        update['winnerId'] = nextCreatorXP > nextOpponentXP
            ? c.creatorId
            : nextOpponentXP > nextCreatorXP
            ? c.opponentId
            : Challenge.tieMarker;
      }

      txn.update(ref, update);

      return true;
    });
  }

  Future<Challenge> finishChallenge(String challengeId) async {
    final ref = _challenges.doc(challengeId);
    String? loserId;
    String? winnerUid;
    bool justFinished = false;

    final result = await _db.runTransaction<Challenge>((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) throw StateError('Challenge not found.');
      final c = Challenge.fromDoc(snap);

      if (c.isCompleted) return c;

      if (!c.isExpired(DateTime.now())) {
        throw StateError('Challenge is still running; it ends at endDate.');
      }

      final String winner = c.creatorXP > c.opponentXP
          ? c.creatorId
          : (c.opponentXP > c.creatorXP ? c.opponentId : Challenge.tieMarker);

      txn.update(ref, {'status': 'completed', 'winnerId': winner});

      justFinished = true;
      winnerUid = winner == Challenge.tieMarker ? null : winner;
      loserId = winner == c.creatorId
          ? c.opponentId
          : (winner == c.opponentId ? c.creatorId : null);

      return Challenge(
        challengeId: c.challengeId,
        creatorId: c.creatorId,
        opponentId: c.opponentId,
        creatorXP: c.creatorXP,
        opponentXP: c.opponentXP,
        startDate: c.startDate,
        endDate: c.endDate,
        status: ChallengeStatus.completed,
        winnerId: winner,
        appliedEventIds: c.appliedEventIds,
      );
    });

    if (justFinished) {
      final message = winnerUid == null
          ? 'Your challenge ended in a tie!'
          : 'Your challenge is over! Check the result.';
      await Future.wait([
        _notifications.createNotification(
          receiverId: result.creatorId,
          type: ChallengeNotificationTypes.completed,
          message: message,
        ),
        _notifications.createNotification(
          receiverId: result.opponentId,
          type: ChallengeNotificationTypes.completed,
          message: message,
        ),
      ]);
      assert(loserId != null || winnerUid == null);
    }

    return result;
  }

  Future<Challenge> finishIfExpired(String challengeId) async {
    final snap = await _challenges.doc(challengeId).get();
    if (!snap.exists) throw StateError('Challenge not found.');
    final c = Challenge.fromDoc(snap);
    if (c.isActive && c.isExpired(DateTime.now())) {
      return finishChallenge(challengeId);
    }
    return c;
  }
}
