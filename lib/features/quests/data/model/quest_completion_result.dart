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
