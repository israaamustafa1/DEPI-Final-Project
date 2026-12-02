import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/gamification_models.dart';
import '../data/services/gamification_firestore_service.dart';
import 'gamification_state.dart';

/// Coordinates the Gamification UI state. Widgets should display this state
/// and must not calculate XP, Levels, Streaks or Badge conditions themselves.
class GamificationCubit extends Cubit<GamificationState> {
  final GamificationFirestoreService _gamificationService;

  GamificationCubit({GamificationFirestoreService? gamificationService})
    : _gamificationService =
          gamificationService ?? GamificationFirestoreService(),
      super(const GamificationState());

  /// Clears in-memory progress (used on sign-out so the next user never sees
  /// the previous user's data). Does not touch Firestore.
  void reset() => emit(const GamificationState());

  Future<void> loadProgress(String userId) async {
    emit(state.copyWith(status: GamificationStatus.loading, clearError: true));
    try {
      final progress = await _gamificationService.getProgress(userId);
      emit(
        state.copyWith(
          status: GamificationStatus.loaded,
          progress: progress,
          clearLastUpdate: true,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GamificationStatus.error,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<GamificationUpdateResult?> completeQuest({
    required String userId,
    required String questId,
    required int xpReward,
    required DateTime completedAt,
    required bool isCompleted,
  }) async {
    emit(state.copyWith(status: GamificationStatus.updating, clearError: true));
    try {
      final result = await _gamificationService.completeQuest(
        userId: userId,
        questId: questId,
        xpReward: xpReward,
        completedAt: completedAt,
        isCompleted: isCompleted,
      );
      emit(
        state.copyWith(
          status: GamificationStatus.loaded,
          progress: result.progress,
          lastUpdate: result,
          clearError: true,
        ),
      );
      return result;
    } catch (error) {
      emit(
        state.copyWith(
          status: GamificationStatus.error,
          errorMessage: error.toString(),
        ),
      );
      return null;
    }
  }
}
