import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gamification_models.dart';
import 'gamification_service.dart';

/// Firebase persistence for Gamification.
///
/// Firestore layout:
/// users/{userId}/gamification/progress
/// users/{userId}/gamification/processed_quests/{questId}
///
/// The transaction makes XP awarding idempotent across devices.
class GamificationFirestoreService {
  final FirebaseFirestore _firestore;

  GamificationFirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _progressRef(String userId) =>
      _firestore
          .collection('users')
          .doc(userId)
          .collection('gamification')
          .doc('progress');

  DocumentReference<Map<String, dynamic>> _processedQuestRef(
    String userId,
    String questId,
  ) =>
      _firestore
          .collection('users')
          .doc(userId)
          .collection('gamification')
          .doc('processed_quests')
          .collection('items')
          .doc(questId);

  Future<GamificationProgress> getProgress(String userId) async {
    _validateUserId(userId);
    final snapshot = await _progressRef(userId).get();
    return GamificationProgress.fromMap(snapshot.data());
  }

  /// Call only after Quest Management has successfully marked the Quest
  /// completed. xpReward must come from the Quest record, not be recalculated.
  Future<GamificationUpdateResult> completeQuest({
    required String userId,
    required String questId,
    required int xpReward,
    required DateTime completedAt,
    required bool isCompleted,
  }) async {
    _validateUserId(userId);
    if (!isCompleted) {
      throw StateError('XP can only be awarded for a completed Quest.');
    }
    if (questId.trim().isEmpty || questId.contains('/')) {
      throw ArgumentError.value(
        questId,
        'questId',
        'Quest ID must be a non-empty Firestore document ID.',
      );
    }
    if (xpReward <= 0) {
      throw ArgumentError.value(xpReward, 'xpReward', 'Must be greater than 0.');
    }

    final progressRef = _progressRef(userId);
    final processedRef = _processedQuestRef(userId, questId);

    return _firestore.runTransaction<GamificationUpdateResult>((transaction) async {
      // All transaction reads happen before any writes.
      final progressSnapshot = await transaction.get(progressRef);
      final processedSnapshot = await transaction.get(processedRef);
      final current = GamificationProgress.fromMap(progressSnapshot.data());

      final previousLevel =
          GamificationService.getLevelProgress(current.totalXp).currentLevel;

      if (processedSnapshot.exists) {
        return GamificationUpdateResult(
          progress: current,
          xpAwarded: 0,
          wasDuplicateQuest: true,
          newlyUnlockedBadges: const [],
          newlyUnlockedTitles: const [],
          didLevelUp: false,
          previousLevel: previousLevel,
          currentLevel: previousLevel,
        );
      }

      final result = GamificationService.awardQuestCompletion(
        currentProgress: current,
        questId: questId,
        xpReward: xpReward,
        completedAt: completedAt,
      );

      transaction.set(progressRef, result.progress.toMap());
      transaction.set(processedRef, {
        'questId': questId,
        'xpReward': xpReward,
        'completedAt': Timestamp.fromDate(completedAt),
        'processedAt': FieldValue.serverTimestamp(),
      });

      return result;
    });
  }

  void _validateUserId(String userId) {
    if (userId.trim().isEmpty || userId.contains('/')) {
      throw ArgumentError.value(
        userId,
        'userId',
        'User ID must be a non-empty Firestore document ID.',
      );
    }
  }
}
