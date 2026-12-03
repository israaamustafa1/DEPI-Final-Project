class LevelConfig {
  LevelConfig._();

  // Kept as a compatibility facade for UserModel and older callers.
  // These thresholds must match GamificationService.levels, the source
  // of truth for all XP and Level calculations.
  static const List<int> thresholds = [
    0, 200, 450, 750, 1100, 1500,
    1950, 2450, 3000, 3600, 4250,
    4950, 5700, 6500, 7350, 8250,
    9200, 10200, 11250, 12350,
  ];

  static int calculateLevel(int totalXp) {
    int level = 1;

    for (int i = 1; i < thresholds.length; i++) {
      if (totalXp >= thresholds[i]) {
        level = i + 1;
      } else {
        break;
      }
    }

    return level;
  }

  static int getPreviousLevelXp(int level) =>
      thresholds[level - 1];

  static int? getNextLevelXp(int level) =>
      level >= thresholds.length ? null : thresholds[level];

  static int? getXpForNextLevel(int level) {
    final nextXp = getNextLevelXp(level);
    if (nextXp == null) return null;

    return nextXp - getPreviousLevelXp(level);
  }
}