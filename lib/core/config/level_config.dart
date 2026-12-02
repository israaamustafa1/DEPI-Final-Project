class LevelConfig {
  LevelConfig._();

  static const List<int> thresholds = [
    0, 100, 250, 450, 700, 1000,
    1400, 1900, 2500, 3200, 4000,
    4900, 5900, 7000, 8200, 9500,
    10900, 12400, 14000, 15700,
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