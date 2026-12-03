/// Data models for RAVEX Gamification.
/// These classes contain data only; calculations live in GamificationService.

class LevelDefinition {
  final int level;
  final int requiredTotalXp;

  const LevelDefinition({required this.level, required this.requiredTotalXp});
}

class LevelProgress {
  final int currentLevel;
  final int totalXp;
  final int xpIntoCurrentLevel;
  final int xpRequiredForNextLevel;
  final int xpRemaining;
  final double progressPercentage;
  final bool isMaxLevel;

  const LevelProgress({
    required this.currentLevel,
    required this.totalXp,
    required this.xpIntoCurrentLevel,
    required this.xpRequiredForNextLevel,
    required this.xpRemaining,
    required this.progressPercentage,
    required this.isMaxLevel,
  });
}

enum BadgeCategory { quest, streak, level, challenge, social }

class BadgeDefinition {
  final String id;
  final String name;
  final String description;
  final BadgeCategory category;
  final int? requiredCompletedQuests;
  final int? requiredBestStreak;
  final int? requiredLevel;
  final bool isEnabled;

  const BadgeDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.requiredCompletedQuests,
    this.requiredBestStreak,
    this.requiredLevel,
    this.isEnabled = true,
  });
}

class TitleDefinition {
  final String id;
  final String name;
  final int requiredLevel;
  final String description;

  const TitleDefinition({
    required this.id,
    required this.name,
    required this.requiredLevel,
    required this.description,
  });
}

/// Persistent progress for one user. Quest IDs are stored in a separate
/// Firestore subcollection so this document does not grow without a limit.
class GamificationProgress {
  final int totalXp;
  final int currentStreak;
  final int bestStreak;
  final String? lastActiveDate; // Local calendar date: yyyy-MM-dd
  final int completedQuestCount;
  final List<String> unlockedBadgeIds;
  final List<String> unlockedTitleIds;

  const GamificationProgress({
    this.totalXp = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastActiveDate,
    this.completedQuestCount = 0,
    this.unlockedBadgeIds = const [],
    this.unlockedTitleIds = const [],
  });

  factory GamificationProgress.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const GamificationProgress();
    return GamificationProgress(
      totalXp: _asInt(map['totalXp']),
      currentStreak: _asInt(map['currentStreak']),
      bestStreak: _asInt(map['bestStreak']),
      lastActiveDate: map['lastActiveDate'] as String?,
      completedQuestCount: _asInt(map['completedQuestCount']),
      unlockedBadgeIds: _asStringList(map['unlockedBadgeIds']),
      unlockedTitleIds: _asStringList(map['unlockedTitleIds']),
    );
  }

  Map<String, dynamic> toMap() => {
    'totalXp': totalXp,
    'currentStreak': currentStreak,
    'bestStreak': bestStreak,
    'lastActiveDate': lastActiveDate,
    'completedQuestCount': completedQuestCount,
    'unlockedBadgeIds': unlockedBadgeIds,
    'unlockedTitleIds': unlockedTitleIds,
  };

  GamificationProgress copyWith({
    int? totalXp,
    int? currentStreak,
    int? bestStreak,
    String? lastActiveDate,
    bool clearLastActiveDate = false,
    int? completedQuestCount,
    List<String>? unlockedBadgeIds,
    List<String>? unlockedTitleIds,
  }) {
    return GamificationProgress(
      totalXp: totalXp ?? this.totalXp,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastActiveDate: clearLastActiveDate
          ? null
          : lastActiveDate ?? this.lastActiveDate,
      completedQuestCount: completedQuestCount ?? this.completedQuestCount,
      unlockedBadgeIds: unlockedBadgeIds ?? this.unlockedBadgeIds,
      unlockedTitleIds: unlockedTitleIds ?? this.unlockedTitleIds,
    );
  }

  static int _asInt(dynamic value) => value is num ? value.toInt() : 0;

  static List<String> _asStringList(dynamic value) =>
      value is Iterable ? value.whereType<String>().toList() : <String>[];
}

class GamificationUpdateResult {
  final GamificationProgress progress;
  final int xpAwarded;
  final int questXpReward;
  final DateTime? questCompletedAt;
  final bool wasDuplicateQuest;
  final List<BadgeDefinition> newlyUnlockedBadges;
  final List<TitleDefinition> newlyUnlockedTitles;
  final bool didLevelUp;
  final int previousLevel;
  final int currentLevel;

  const GamificationUpdateResult({
    required this.progress,
    required this.xpAwarded,
    required this.questXpReward,
    required this.questCompletedAt,
    required this.wasDuplicateQuest,
    required this.newlyUnlockedBadges,
    required this.newlyUnlockedTitles,
    required this.didLevelUp,
    required this.previousLevel,
    required this.currentLevel,
  });
}
