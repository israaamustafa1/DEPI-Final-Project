
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depi_final_project/features/quests/data/model/quest_model.dart';

class QuestService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) {
    return _db.collection('users').doc(uid).collection('quests');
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
    // Add extra time to an existing quest.
  Future<void> addQuestTime({
    required String uid,
    required String questId,
    required int addedMinutes,
    required int remainingSeconds,
    required String timerStatus,
  }) async {
    if (addedMinutes <= 0) {
      throw Exception('Added time must be greater than zero.');
    }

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
        throw Exception('Cannot add time to a completed quest.');
      }

      final currentDuration =
          (data['durationMinutes'] as num?)?.toInt() ?? 25;

      transaction.update(questRef, {
        'durationMinutes': currentDuration + addedMinutes,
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
