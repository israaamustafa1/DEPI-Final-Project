import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gamification_models.dart';
import 'gamification_service.dart';

/// Firebase persistence for Gamification.
///
/// Firestore layout:
/// users/{userId}/gamification/progress
/// users/{userId}/gamification/processed_quests/items/{questId}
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
  ) => _firestore
      .collection('users')
      .doc(userId)
      .collection('gamification')
      .doc('processed_quests')
      .collection('items')
      .doc(questId);

  /// Reads progress and safely migrates legacy XP when necessary.
  ///
  /// During migration, the greater XP value is preserved so that
  /// previously awarded XP is never lost.
  Future<GamificationProgress> getProgress(String userId) async {
    _validateUserId(userId);

    final progressRef = _progressRef(userId);
    final userRef = _firestore.collection('users').doc(userId);

    return _firestore.runTransaction<GamificationProgress>((transaction) async {
      final progressSnapshot = await transaction.get(progressRef);
      final userSnapshot = await transaction.get(userRef);

      final legacyXp = userSnapshot.exists
          ? ((userSnapshot.data()?['xp'] as num?)?.toInt() ?? 0)
          : 0;

      final safeLegacyXp = legacyXp < 0 ? 0 : legacyXp;

      final existingProgress = progressSnapshot.exists
          ? GamificationProgress.fromMap(progressSnapshot.data())
          : const GamificationProgress();

      final preservedXp = existingProgress.totalXp > safeLegacyXp
          ? existingProgress.totalXp
          : safeLegacyXp;

      final migratedProgress = existingProgress.copyWith(totalXp: preservedXp);

      if (!progressSnapshot.exists ||
          migratedProgress.totalXp != existingProgress.totalXp) {
        transaction.set(progressRef, migratedProgress.toMap());
      }

      return migratedProgress;
    });
  }

  /// Atomically completes a Quest and awards its stored XP reward.
  ///
  /// Quest Management owns the reward value.
  /// Gamification owns XP, levels, streaks and rewards calculations.
  ///
  /// The Quest status, progress, processed record and legacy user mirrors
  /// are committed in one Firestore transaction.
  Future<GamificationUpdateResult> completeQuest({
    required String userId,
    required String questId,
  }) async {
    _validateUserId(userId);

    if (questId.trim().isEmpty || questId.contains('/')) {
      throw ArgumentError.value(
        questId,
        'questId',
        'Quest ID must be a non-empty Firestore document ID.',
      );
    }

    final progressRef = _progressRef(userId);
    final processedRef = _processedQuestRef(userId, questId);
    final userRef = _firestore.collection('users').doc(userId);
    final questRef = userRef.collection('quests').doc(questId);

    final completedAt = DateTime.now();

    return _firestore.runTransaction<GamificationUpdateResult>((
      transaction,
    ) async {
      // All reads must happen before any transaction writes.
      final questSnapshot = await transaction.get(questRef);
      final progressSnapshot = await transaction.get(progressRef);
      final processedSnapshot = await transaction.get(processedRef);
      final userSnapshot = await transaction.get(userRef);

      if (!questSnapshot.exists) {
        throw StateError('Quest not found.');
      }

      if (!userSnapshot.exists) {
        throw StateError('User account not found.');
      }

      final userData = userSnapshot.data()!;
      final legacyXp = (userData['xp'] as num?)?.toInt() ?? 0;
      final safeLegacyXp = legacyXp < 0 ? 0 : legacyXp;

      final storedProgress = progressSnapshot.exists
          ? GamificationProgress.fromMap(progressSnapshot.data())
          : const GamificationProgress();

      // Preserve XP if the legacy user document is ahead of progress.
      final preservedXp = storedProgress.totalXp > safeLegacyXp
          ? storedProgress.totalXp
          : safeLegacyXp;

      final current = storedProgress.copyWith(totalXp: preservedXp);

      final previousLevel = GamificationService.getLevelProgress(
        current.totalXp,
      ).currentLevel;

      final questData = questSnapshot.data()!;
      final processedData = processedSnapshot.data();

      // Case 1: This Quest has already been processed by the new system.
      if (processedSnapshot.exists) {
        transaction.set(progressRef, current.toMap());

        transaction.update(userRef, {
          'xp': current.totalXp,
          'level': previousLevel,
        });
        final storedXpReward =
            (processedData?['xpReward'] as num?)?.toInt() ??
            (questData['xp'] as num?)?.toInt() ??
            0;

        final storedCompletedAt =
            processedData?['completedAt'] ?? questData['completedAt'];

        final originalCompletedAt = storedCompletedAt is Timestamp
            ? storedCompletedAt.toDate()
            : null;

        return GamificationUpdateResult(
          progress: current,
          xpAwarded: 0,
          wasDuplicateQuest: true,
          newlyUnlockedBadges: const [],
          newlyUnlockedTitles: const [],
          didLevelUp: false,
          previousLevel: previousLevel,
          currentLevel: previousLevel,
          questXpReward: storedXpReward,
          questCompletedAt: originalCompletedAt,
        );
      }

      // Case 2: This Quest was completed by the legacy system.
      // Its XP was already awarded to users/{uid}.xp.
      // Register it without awarding XP again.
      if (questData['status']?.toString() == 'completed') {
        final legacyCompletedAt = questData['completedAt'];

        final legacyXpReward = (questData['xp'] as num?)?.toInt() ?? 0;

        final originalCompletedAt = legacyCompletedAt is Timestamp
            ? legacyCompletedAt.toDate()
            : null;

        transaction.set(progressRef, current.toMap());

        transaction.set(processedRef, {
          'questId': questId,
          'xpReward': legacyXpReward,
          'completedAt': legacyCompletedAt is Timestamp
              ? legacyCompletedAt
              : null,
          'processedAt': FieldValue.serverTimestamp(),
          'migratedFromLegacyCompletion': true,
        });

        transaction.update(userRef, {
          'xp': current.totalXp,
          'level': previousLevel,
        });

        return GamificationUpdateResult(
          progress: current,
          xpAwarded: 0,
          wasDuplicateQuest: true,
          newlyUnlockedBadges: const [],
          newlyUnlockedTitles: const [],
          didLevelUp: false,
          previousLevel: previousLevel,
          currentLevel: previousLevel,
          questXpReward: legacyXpReward,
          questCompletedAt: originalCompletedAt,
        );
      }

      // Case 3: A new Quest completion.
      final xpReward = (questData['xp'] as num?)?.toInt() ?? 0;

      if (xpReward <= 0) {
        throw StateError('Quest has an invalid XP reward.');
      }

      final storedCompletedAt = questData['completedAt'];

      final effectiveCompletedAt = storedCompletedAt is Timestamp
          ? storedCompletedAt.toDate()
          : completedAt;

      final result = GamificationService.awardQuestCompletion(
        currentProgress: current,
        questId: questId,
        xpReward: xpReward,
        completedAt: effectiveCompletedAt,
      );

      final currentLevel = GamificationService.getLevelProgress(
        result.progress.totalXp,
      ).currentLevel;

      // Complete the Quest and stop its timer.
      transaction.update(questRef, {
        'status': 'completed',
        'completedAt': Timestamp.fromDate(effectiveCompletedAt),
        'timerStatus': 'paused',
        'timerUpdatedAt': FieldValue.serverTimestamp(),
      });

      // Save Gamification progress.
      transaction.set(progressRef, result.progress.toMap());

      // Save the idempotency record.
      transaction.set(processedRef, {
        'questId': questId,
        'xpReward': xpReward,
        'completedAt': Timestamp.fromDate(effectiveCompletedAt),
        'processedAt': FieldValue.serverTimestamp(),
      });

      // Keep the legacy user fields synchronized.
      transaction.update(userRef, {
        'xp': result.progress.totalXp,
        'level': currentLevel,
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
