import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:depi_final_project/features/gamification/cubit/gamification_cubit.dart';
import 'package:depi_final_project/features/gamification/cubit/gamification_state.dart';
import 'package:depi_final_project/features/gamification/data/models/gamification_models.dart';

/// Test double: no Firebase access, state is pushed manually.
class FakeGamificationCubit extends Cubit<GamificationState>
    implements GamificationCubit {
  FakeGamificationCubit(super.initialState);

  void push(GamificationState state) => emit(state);

  @override
  Future<void> loadProgress(String userId) async {}

  @override
  Future<GamificationUpdateResult?> completeQuest({
    required String userId,
    required String questId,
    required int xpReward,
    required DateTime completedAt,
    required bool isCompleted,
  }) async => null;

  @override
  void reset() => emit(const GamificationState());
}
