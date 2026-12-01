
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depi_final_project/features/quests/data/model/quest_model.dart';

class QuestCompletionResult {
  final int xpEarned;
  final int totalXp;
  final int level;
  final int previousLevelXp;
  final int currentLevelXp;
  final int? nextLevelXp;
  final int? xpForNextLevel;
  final bool leveledUp;
  final bool alreadyCompleted;

  const QuestCompletionResult({
    required this.xpEarned,
    required this.totalXp,
    required this.level,
    required this.previousLevelXp,
    required this.currentLevelXp,
    required this.nextLevelXp,
    required this.xpForNextLevel,
    required this.leveledUp,
    required this.alreadyCompleted,
  });
}

class QuestService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const List<int> _levelThresholds = [
    0,
    100,
    250,
    450,
    700,
    1000,
    1400,
    1900,
    2500,
    3200,
    4000,
    4900,
    5900,
    7000,
    8200,
    9500,
    10900,
    12400,
    14000,
    15700,
  ];

  CollectionReference<Map<String, dynamic>> _col(String uid) {
    return _db.collection('users').doc(uid).collection('quests');
  }

  int _calculateLevel(int totalXp) {
    int level = 1;

    for (int i = 1; i < _levelThresholds.length; i++) {
      if (totalXp >= _levelThresholds[i]) {
        level = i + 1;
      } else {
        break;
      }
    }

    return level;
  }

  QuestCompletionResult _buildCompletionResult({
    required int xpEarned,
    required int totalXp,
    required int oldLevel,
    required bool alreadyCompleted,
  }) {
    final newLevel = _calculateLevel(totalXp);

    final previousLevelXp = _levelThresholds[newLevel - 1];

    final hasNextLevel = newLevel < _levelThresholds.length;

    final nextLevelXp =
        hasNextLevel ? _levelThresholds[newLevel] : null;

    final xpForNextLevel =
        hasNextLevel ? nextLevelXp! - previousLevelXp : null;

    return QuestCompletionResult(
      xpEarned: xpEarned,
      totalXp: totalXp,
      level: newLevel,
      previousLevelXp: previousLevelXp,
      currentLevelXp: totalXp - previousLevelXp,
      nextLevelXp: nextLevelXp,
      xpForNextLevel: xpForNextLevel,
      leveledUp: newLevel > oldLevel,
      alreadyCompleted: alreadyCompleted,
    );
  }

  // Create a new quest.
  Future<void> createQuest(QuestModel quest) async {
    _validateDuration(quest.durationMinutes);
    _validateTitle(quest.title);

    final doc = _col(quest.uid).doc();

    final newQuest = quest.copyWith(
      id: doc.id,
      xp: quest.difficulty.xp,
      remainingSeconds: quest.durationMinutes * 60,
      timerStatus: 'idle',
    );

    await doc.set(newQuest.toJson());
  }

  // Listen to all quests belonging to a user.
  Stream<List<QuestModel>> getQuests(String uid) {
    return _col(uid).orderBy('dueDate').snapshots().map((snap) {
      return snap.docs.map((doc) {
        final data = doc.data();

        data['id'] = doc.id;

        return QuestModel.fromJson(data);
      }).toList();
    });
  }

  // Update an existing active quest.
  Future<void> updateQuest(QuestModel quest) async {
    _validateDuration(quest.durationMinutes);
    _validateTitle(quest.title);

    final questRef = _col(quest.uid).doc(quest.id);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(questRef);

      if (!snapshot.exists) {
        throw Exception('Quest not found.');
      }

      final originalData = snapshot.data()!;

      final originalStatus =
          originalData['status']?.toString() ?? 'pending';

      // Completed quests cannot be edited at all.
      if (originalStatus == QuestStatus.completed.name) {
        throw Exception('Completed quests cannot be edited.');
      }

      final oldDurationMinutes =
          (originalData['durationMinutes'] as num?)?.toInt() ?? 25;

      final oldDurationSeconds = oldDurationMinutes * 60;

      final oldRemainingSeconds =
          (originalData['remainingSeconds'] as num?)?.toInt() ??
          oldDurationSeconds;

      final oldTimerStatus =
          originalData['timerStatus']?.toString() ?? 'idle';

      int newRemainingSeconds = oldRemainingSeconds;

      // If duration changes, preserve the elapsed time.
      if (quest.durationMinutes != oldDurationMinutes) {
        final elapsedSeconds =
            oldDurationSeconds - oldRemainingSeconds;

        newRemainingSeconds =
            (quest.durationMinutes * 60 - elapsedSeconds)
                .clamp(0, 2147483647);
      }

      transaction.update(questRef, {
        'title': quest.title.trim(),
        'description': quest.description.trim(),
        'difficulty': quest.difficulty.name,
        'xp': quest.difficulty.xp,
        'durationMinutes': quest.durationMinutes,
        'dueDate': Timestamp.fromDate(quest.dueDate),
        'remainingSeconds': newRemainingSeconds,
        'timerStatus': oldTimerStatus,
      });
    });
  }

  // Save the current timer state.
  Future<void> saveTimerState({
    required String uid,
    required String questId,
    required int remainingSeconds,
    required String timerStatus,
  }) async {
    if (remainingSeconds < 0) {
      throw Exception('Remaining time cannot be negative.');
    }

    const allowedStatuses = {
      'idle',
      'running',
      'paused',
      'finished',
    };

    if (!allowedStatuses.contains(timerStatus)) {
      throw Exception('Invalid timer status.');
    }

    final questRef = _col(uid).doc(questId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(questRef);

      if (!snapshot.exists) {
        throw Exception('Quest not found.');
      }

      final data = snapshot.data()!;

      if (data['status'] == QuestStatus.completed.name) {
        throw Exception(
          'Cannot update the timer of a completed quest.',
        );
      }

      transaction.update(questRef, {
        'remainingSeconds': remainingSeconds,
        'timerStatus': timerStatus,
        'timerUpdatedAt': Timestamp.now(),
      });
    });
  }

  // Delete a quest.
  Future<void> deleteQuest(String uid, String questId) async {
    final questRef = _col(uid).doc(questId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(questRef);

      if (!snapshot.exists) {
        throw Exception('Quest not found.');
      }

      transaction.delete(questRef);
    });
  }

  // Complete a quest and award XP exactly once.
  Future<QuestCompletionResult> completeQuest(
    String uid,
    String questId,
  ) async {
    final userRef = _db.collection('users').doc(uid);
    final questRef = _col(uid).doc(questId);

    return _db.runTransaction<QuestCompletionResult>(
      (transaction) async {
        final questSnapshot = await transaction.get(questRef);

        if (!questSnapshot.exists) {
          throw Exception('Quest not found.');
        }

        final userSnapshot = await transaction.get(userRef);

        if (!userSnapshot.exists) {
          throw Exception('User account not found.');
        }

        final questData = questSnapshot.data()!;
        final userData = userSnapshot.data()!;

        final currentTotalXp =
            (userData['xp'] as num?)?.toInt() ?? 0;

        if (currentTotalXp < 0) {
          throw Exception('User XP cannot be negative.');
        }

        final oldLevel = _calculateLevel(currentTotalXp);

        // Prevent duplicate XP awards.
        if (questData['status'] == QuestStatus.completed.name) {
          return _buildCompletionResult(
            xpEarned: 0,
            totalXp: currentTotalXp,
            oldLevel: oldLevel,
            alreadyCompleted: true,
          );
        }

        final difficulty = QuestDifficulty.values.firstWhere(
          (d) => d.name == questData['difficulty'],
          orElse: () => QuestDifficulty.medium,
        );

        final questXp = difficulty.xp;

        final newTotalXp = currentTotalXp + questXp;
        final newLevel = _calculateLevel(newTotalXp);

        // Complete the quest and stop its timer.
        transaction.update(questRef, {
          'status': QuestStatus.completed.name,
          'completedAt': Timestamp.now(),
          'xp': questXp,
          'difficulty': difficulty.name,
          'timerStatus': 'paused',
          'timerUpdatedAt': Timestamp.now(),
        });

        // Update user XP and level atomically.
        transaction.update(userRef, {
          'xp': newTotalXp,
          'level': newLevel,
        });

        return _buildCompletionResult(
          xpEarned: questXp,
          totalXp: newTotalXp,
          oldLevel: oldLevel,
          alreadyCompleted: false,
        );
      },
    );
  }

  // Change quest status without completing it.
  Future<void> updateStatus(
    String uid,
    String questId,
    QuestStatus status,
  ) async {
    if (status == QuestStatus.completed) {
      throw Exception(
        'Use completeQuest to complete a quest and award XP.',
      );
    }

    final questRef = _col(uid).doc(questId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(questRef);

      if (!snapshot.exists) {
        throw Exception('Quest not found.');
      }

      final currentStatus = snapshot.data()!['status'];

      if (currentStatus == QuestStatus.completed.name) {
        throw Exception('Completed quests cannot be reopened.');
      }

      transaction.update(questRef, {
        'status': status.name,
      });
    });
  }

  void _validateDuration(int durationMinutes) {
    if (durationMinutes <= 0) {
      throw Exception(
        'Quest duration must be greater than zero.',
      );
    }
  }

  void _validateTitle(String title) {
    if (title.trim().isEmpty) {
      throw Exception('Quest title is required.');
    }
  }
}
