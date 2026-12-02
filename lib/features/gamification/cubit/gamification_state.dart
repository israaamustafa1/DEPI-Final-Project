import '../data/models/gamification_models.dart';

enum GamificationStatus { initial, loading, loaded, updating, error }

class GamificationState {
  final GamificationStatus status;
  final GamificationProgress? progress;
  final GamificationUpdateResult? lastUpdate;
  final String? errorMessage;

  const GamificationState({
    this.status = GamificationStatus.initial,
    this.progress,
    this.lastUpdate,
    this.errorMessage,
  });

  GamificationState copyWith({
    GamificationStatus? status,
    GamificationProgress? progress,
    GamificationUpdateResult? lastUpdate,
    String? errorMessage,
    bool clearLastUpdate = false,
    bool clearError = false,
  }) {
    return GamificationState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      lastUpdate: clearLastUpdate ? null : lastUpdate ?? this.lastUpdate,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
