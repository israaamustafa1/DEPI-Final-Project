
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

  // XP required to reach each level.
  static const List<int> _levelThresholds = [
    0,      // Level 1
    100,    // Level 2
    250,    // Level 3
    450,    // Level 4
    700,    // Level 5
    1000,   // Level 6
    1400,   // Level 7
    1900,   // Level 8
    2500,   // Level 9
    3200,   // Level 10
    4000,   // Level 11
    4900,   // Level 12
    5900,   // Level 13
    7000,   // Level 14
    8200,   // Level 15
    9500,   // Level 16
    10900,  // Level 17
    12400,  // Level 18
    14000,  // Level 19
    15700,  // Level 20
  ];

  CollectionReference<Map<String, dynamic>> _col(String uid) {
    return _db.collection('users').doc(uid).collection('quests');
  }

  // Calculate level using total XP.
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

  // Build the result returned after completing a quest.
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
    );

    await doc.set(newQuest.toJson());
  }

  // Listen to all quests belonging to a user.
  Stream<List<QuestModel>> getQuests(String uid) {
    return _col(uid).orderBy('dueDate').snapshots().map((snap) {
      return snap.docs.map((doc) {
        final data = doc.data();

        // Firestore document ID is the source of truth.
        data['id'] = doc.id;

        return QuestModel.fromJson(data);
      }).toList();
    });
  }

  // Update an existing quest.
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

      final originalStatus = QuestStatus.values.firstWhere(
        (s) => s.name == originalData['status'],
        orElse: () => QuestStatus.pending,
      );

      final originalDifficulty = QuestDifficulty.values.firstWhere(
        (d) => d.name == originalData['difficulty'],
        orElse: () => QuestDifficulty.medium,
      );

      final originalXp =
          (originalData['xp'] as num?)?.toInt() ??
          originalDifficulty.xp;

      // Completed quests cannot change their difficulty or XP.
      final difficulty = originalStatus == QuestStatus.completed
          ? originalDifficulty
          : quest.difficulty;

      final xp = originalStatus == QuestStatus.completed
          ? originalXp
          : difficulty.xp;

      transaction.update(questRef, {
        'title': quest.title.trim(),
        'description': quest.description.trim(),
        'difficulty': difficulty.name,
        'xp': xp,
        'durationMinutes': quest.durationMinutes,
        'dueDate': Timestamp.fromDate(quest.dueDate),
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

        // Do not award XP twice.
        if (questData['status'] == QuestStatus.completed.name) {
          return _buildCompletionResult(
            xpEarned: 0,
            totalXp: currentTotalXp,
            oldLevel: oldLevel,
            alreadyCompleted: true,
          );
        }

        // Read difficulty and use its XP as the source of truth.
        final difficulty = QuestDifficulty.values.firstWhere(
          (d) => d.name == questData['difficulty'],
          orElse: () => QuestDifficulty.medium,
        );

        final questXp = difficulty.xp;

        final newTotalXp = currentTotalXp + questXp;
        final newLevel = _calculateLevel(newTotalXp);

        // Mark the quest as completed.
        transaction.update(questRef, {
          'status': QuestStatus.completed.name,
          'completedAt': Timestamp.now(),
          'xp': questXp,
          'difficulty': difficulty.name,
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
