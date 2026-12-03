import 'dart:async';

//import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depi_final_project/features/quests/cubit/quest_state.dart';
import 'package:depi_final_project/features/quests/data/model/quest_model.dart';
import 'package:depi_final_project/features/quests/data/services/quest_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class QuestCubit extends Cubit<QuestState> {
  QuestCubit() : super(QuestInitial());

  final QuestService _service = QuestService();

  StreamSubscription<List<QuestModel>>? _sub;

  List<QuestModel> _quests = [];

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('You must be logged in to manage quests.');
    }

    return user.uid;
  }

  bool get isLoggedIn => FirebaseAuth.instance.currentUser != null;

  QuestModel? questById(String id) {
    for (final quest in _quests) {
      if (quest.id == id) return quest;
    }

    return null;
  }

  void loadQuests() {
    emit(QuestListLoading());

    _sub?.cancel();

    try {
      _sub = _service
          .getQuests(_uid)
          .listen(
            (quests) {
              _quests = quests;
              emit(QuestListLoaded(quests));
            },
            onError: (Object error, StackTrace stackTrace) {
              debugPrint('========== QUEST LOAD ERROR ==========');

              if (error is FirebaseException) {
                debugPrint('Firebase Error Code: ${error.code}');
                debugPrint('Firebase Error Message: ${error.message}');
                debugPrint('Firebase Plugin: ${error.plugin}');
              } else {
                debugPrint('Error Type: ${error.runtimeType}');
                debugPrint('Error: $error');
              }

              debugPrint('Stack Trace: $stackTrace');
              debugPrint('======================================');

              emit(
                QuestListError('Could not load your quests. Please try again.'),
              );
            },
          );
    } catch (e) {
      emit(QuestListError('Could not load your quests. Please try again.'));
    }
  }

  Future<void> createQuest({
    required String title,
    required String description,
    required QuestDifficulty difficulty,
    required DateTime dueDate,
    int durationMinutes = 25,
  }) {
    return _run(QuestAction.create, () {
      final quest = QuestModel(
        id: '',
        uid: _uid,
        title: title,
        description: description,
        difficulty: difficulty,
        xp: difficulty.xp,
        durationMinutes: durationMinutes,
        dueDate: dueDate,
        status: QuestStatus.pending,
        createdAt: DateTime.now(),
      );

      return _service.createQuest(quest);
    });
  }

  Future<void> updateQuest(QuestModel quest) {
    return _run(QuestAction.update, () => _service.updateQuest(quest));
  }

  Future<void> deleteQuest(String questId) {
    return _run(QuestAction.delete, () => _service.deleteQuest(_uid, questId));
  }

  Future<void> saveTimerState({
    required String questId,
    required int remainingSeconds,
    required String timerStatus,
  }) async {
    if (!isLoggedIn) return;

    try {
      await _service.saveTimerState(
        uid: _uid,
        questId: questId,
        remainingSeconds: remainingSeconds,
        timerStatus: timerStatus,
      );
    } catch (_) {}
  }

  Future<void> addQuestTime({
    required String questId,
    required int addedMinutes,
    required int remainingSeconds,
    required String timerStatus,
  }) async {
    await _service.addQuestTime(
      uid: _uid,
      questId: questId,
      addedMinutes: addedMinutes,
      remainingSeconds: remainingSeconds,
      timerStatus: timerStatus,
    );
  }

  Future<void> completeQuest(String questId) async {
    emit(QuestActionLoading());

    try {
      final result = await _service.completeQuest(_uid, questId);

      emit(QuestActionSuccess(QuestAction.complete, completionResult: result));
    } on FirebaseException catch (e) {
      emit(
        QuestActionError(
          e.message ?? 'Something went wrong. Please try again.',
        ),
      );
    } catch (e) {
      emit(QuestActionError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<bool> updateStatus(String questId, QuestStatus status) async {
    try {
      await _service.updateStatus(_uid, questId, status);

      emit(QuestActionSuccess(QuestAction.status));

      return true;
    } on FirebaseException catch (e) {
      emit(QuestActionError(e.message ?? 'Could not update quest status.'));

      return false;
    } catch (e) {
      emit(QuestActionError(e.toString().replaceFirst('Exception: ', '')));

      return false;
    }
  }

  Future<void> _run(
    QuestAction action,
    Future<void> Function() job, {
    bool showLoading = true,
  }) async {
    if (showLoading) {
      emit(QuestActionLoading());
    }

    try {
      await job();
      emit(QuestActionSuccess(action));
    } on FirebaseException catch (e) {
      emit(
        QuestActionError(
          e.message ?? 'Something went wrong. Please try again.',
        ),
      );
    } catch (e) {
      emit(QuestActionError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
