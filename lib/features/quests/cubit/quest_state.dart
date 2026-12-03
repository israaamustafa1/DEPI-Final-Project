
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

enum QuestAction {
  create,
  update,
  delete,
  complete,
  status,
}

abstract class QuestState {}

class QuestInitial extends QuestState {}

class QuestListLoading extends QuestState {}

class QuestListLoaded extends QuestState {
  final List<QuestModel> quests;

  QuestListLoaded(this.quests);
}

class QuestListError extends QuestState {
  final String message;

  QuestListError(this.message);
}

class QuestActionLoading extends QuestState {}

class QuestActionSuccess extends QuestState {
  final QuestAction action;
  final QuestCompletionResult? completionResult;

  QuestActionSuccess(
    this.action, {
    this.completionResult,
  });
}

class QuestActionError extends QuestState {
  final String message;

  QuestActionError(this.message);
}
