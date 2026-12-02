
import 'package:depi_final_project/features/quests/data/model/quest_model.dart';
import 'package:depi_final_project/features/quests/data/services/quest_service.dart';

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
