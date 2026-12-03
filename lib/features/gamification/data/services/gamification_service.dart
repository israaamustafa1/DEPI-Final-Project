import '../models/gamification_models.dart';

/// Business rules for XP, Levels, Streaks, Badges and Level Titles.
/// This class has no Firebase or UI dependency.
class GamificationService {
  GamificationService._();

  /// Reference values for Quest Management. The service awards the xpReward
  /// sent with a completed Quest; it does not calculate XP from difficulty.
  static const int easyQuestXp = 10;
  static const int mediumQuestXp = 20;
  static const int hardQuestXp = 30;

  /// Cumulative XP required to enter each level (approved RAVEX progression).
  static const List<LevelDefinition> levels = [
    LevelDefinition(level: 1, requiredTotalXp: 0),
    LevelDefinition(level: 2, requiredTotalXp: 200),
    LevelDefinition(level: 3, requiredTotalXp: 450),
    LevelDefinition(level: 4, requiredTotalXp: 750),
    LevelDefinition(level: 5, requiredTotalXp: 1100),
    LevelDefinition(level: 6, requiredTotalXp: 1500),
    LevelDefinition(level: 7, requiredTotalXp: 1950),
    LevelDefinition(level: 8, requiredTotalXp: 2450),
    LevelDefinition(level: 9, requiredTotalXp: 3000),
    LevelDefinition(level: 10, requiredTotalXp: 3600),
    LevelDefinition(level: 11, requiredTotalXp: 4250),
    LevelDefinition(level: 12, requiredTotalXp: 4950),
    LevelDefinition(level: 13, requiredTotalXp: 5700),
    LevelDefinition(level: 14, requiredTotalXp: 6500),
    LevelDefinition(level: 15, requiredTotalXp: 7350),
    LevelDefinition(level: 16, requiredTotalXp: 8250),
    LevelDefinition(level: 17, requiredTotalXp: 9200),
    LevelDefinition(level: 18, requiredTotalXp: 10200),
    LevelDefinition(level: 19, requiredTotalXp: 11250),
    LevelDefinition(level: 20, requiredTotalXp: 12350),
  ];

  /// MVP badges enabled now: Quest, Streak and Level.
  /// Challenge and Social are intentionally deferred until their modules
  /// provide confirmed data contracts.
  static const List<BadgeDefinition> badges = [
    BadgeDefinition(
      id: 'first_launch',
      name: 'First Launch',
      description: 'Complete your first Quest.',
      category: BadgeCategory.quest,
      requiredCompletedQuests: 1,
    ),
    BadgeDefinition(
      id: 'star_explorer',
      name: 'Star Explorer',
      description: 'Complete 10 Quests.',
      category: BadgeCategory.quest,
      requiredCompletedQuests: 10,
    ),
    BadgeDefinition(
      id: 'quest_master',
      name: 'Quest Master',
      description: 'Complete 25 Quests.',
      category: BadgeCategory.quest,
      requiredCompletedQuests: 25,
    ),
    BadgeDefinition(
      id: 'spark',
      name: 'Spark',
      description: 'Reach a 3-day best streak.',
      category: BadgeCategory.streak,
      requiredBestStreak: 3,
    ),
    BadgeDefinition(
      id: 'flame_keeper',
      name: 'Flame Keeper',
      description: 'Reach a 7-day best streak.',
      category: BadgeCategory.streak,
      requiredBestStreak: 7,
    ),
    BadgeDefinition(
      id: 'eternal_flame',
      name: 'Eternal Flame',
      description: 'Reach a 14-day best streak.',
      category: BadgeCategory.streak,
      requiredBestStreak: 14,
    ),
    BadgeDefinition(
      id: 'rising_star',
      name: 'Rising Star',
      description: 'Reach Level 3.',
      category: BadgeCategory.level,
      requiredLevel: 3,
    ),
    BadgeDefinition(
      id: 'galactic_elite',
      name: 'Galactic Elite',
      description: 'Reach Level 5.',
      category: BadgeCategory.level,
      requiredLevel: 5,
    ),
  ];

  static const List<TitleDefinition> titles = [
    TitleDefinition(
      id: 'moon_walker',
      name: 'Moon Walker',
      requiredLevel: 2,
      description: 'Unlocked at Level 2.',
    ),
    TitleDefinition(
      id: 'space_explorer',
      name: 'Space Explorer',
      requiredLevel: 3,
      description: 'Unlocked at Level 3.',
    ),
    TitleDefinition(
      id: 'cosmic_voyager',
      name: 'Cosmic Voyager',
      requiredLevel: 5,
      description: 'Unlocked at Level 5.',
    ),
    TitleDefinition(
      id: 'nebula_guardian',
      name: 'Nebula Guardian',
      requiredLevel: 8,
      description: 'Unlocked at Level 8.',
    ),
    TitleDefinition(
      id: 'galactic_legend',
      name: 'Galactic Legend',
      requiredLevel: 10,
      description: 'Unlocked at Level 10.',
    ),
  ];

  static LevelProgress getLevelProgress(int totalXp) {
    final safeXp = totalXp < 0 ? 0 : totalXp;
    var currentIndex = 0;
    for (var i = 0; i < levels.length; i++) {
      if (safeXp >= levels[i].requiredTotalXp) {
        currentIndex = i;
      } else {
        break;
      }
    }

    final current = levels[currentIndex];
    final isMaxLevel = currentIndex == levels.length - 1;
    if (isMaxLevel) {
      return LevelProgress(
        currentLevel: current.level,
        totalXp: safeXp,
        xpIntoCurrentLevel: safeXp - current.requiredTotalXp,
        xpRequiredForNextLevel: 0,
        xpRemaining: 0,
        progressPercentage: 1,
        isMaxLevel: true,
      );
    }

    final next = levels[currentIndex + 1];
    final span = next.requiredTotalXp - current.requiredTotalXp;
    final intoLevel = safeXp - current.requiredTotalXp;
    return LevelProgress(
      currentLevel: current.level,
      totalXp: safeXp,
      xpIntoCurrentLevel: intoLevel,
      xpRequiredForNextLevel: span,
      xpRemaining: next.requiredTotalXp - safeXp,
      progressPercentage: (intoLevel / span).clamp(0.0, 1.0).toDouble(),
      isMaxLevel: false,
    );
  }

  /// A streak remains visible through the day after the last active day.
  static int getEffectiveCurrentStreak({
    required GamificationProgress progress,
    required DateTime now,
  }) {
    final lastDate = progress.lastActiveDate;
    if (lastDate == null) return 0;
    final gap = _dayDifference(lastDate, _dateKey(now));
    return gap >= 0 && gap <= 1 ? progress.currentStreak : 0;
  }

  /// Calculates a single Quest completion. Persistence and cross-device
  /// idempotency are handled by GamificationFirestoreService.
  static GamificationUpdateResult awardQuestCompletion({
    required GamificationProgress currentProgress,
    required String questId,
    required int xpReward,
    required DateTime completedAt,
  }) {
    if (questId.trim().isEmpty) {
      throw ArgumentError.value(questId, 'questId', 'Must not be empty.');
    }
    if (xpReward <= 0) {
      throw ArgumentError.value(
        xpReward,
        'xpReward',
        'Must be greater than 0.',
      );
    }

    final previousLevel = getLevelProgress(currentProgress.totalXp)
        .currentLevel;
    final activeDate = _dateKey(completedAt);

    final previousDate = currentProgress.lastActiveDate;
    var nextStreak = currentProgress.currentStreak;
    var nextLastActiveDate = previousDate;

    if (previousDate == null) {
      nextStreak = 1;
      nextLastActiveDate = activeDate;
    } else {
      final gap = _dayDifference(previousDate, activeDate);
      if (gap == 0) {
        // More than one Quest on the same day does not increase the streak.
      } else if (gap == 1) {
        nextStreak = currentProgress.currentStreak + 1;
        nextLastActiveDate = activeDate;
      } else if (gap > 1) {
        nextStreak = 1;
        nextLastActiveDate = activeDate;
      }
      // An older/out-of-order completion earns XP, but cannot rewind streak.
    }

    final newTotalXp = currentProgress.totalXp + xpReward;
    final level = getLevelProgress(newTotalXp);
    final newQuestCount = currentProgress.completedQuestCount + 1;
    final bestStreak = nextStreak > currentProgress.bestStreak
        ? nextStreak
        : currentProgress.bestStreak;

    final newBadges = badges
        .where((badge) {
          if (!badge.isEnabled ||
              currentProgress.unlockedBadgeIds.contains(badge.id)) {
            return false;
          }
          return (badge.requiredCompletedQuests != null &&
                  newQuestCount >= badge.requiredCompletedQuests!) ||
              (badge.requiredBestStreak != null &&
                  bestStreak >= badge.requiredBestStreak!) ||
              (badge.requiredLevel != null &&
                  level.currentLevel >= badge.requiredLevel!);
        })
        .toList(growable: false);

    final newTitles = titles
        .where(
          (title) =>
              !currentProgress.unlockedTitleIds.contains(title.id) &&
              level.currentLevel >= title.requiredLevel,
        )
        .toList(growable: false);

    final updated = currentProgress.copyWith(
      totalXp: newTotalXp,
      currentStreak: nextStreak,
      bestStreak: bestStreak,
      lastActiveDate: nextLastActiveDate,
      completedQuestCount: newQuestCount,
      unlockedBadgeIds: [
        ...currentProgress.unlockedBadgeIds,
        ...newBadges.map((item) => item.id),
      ],
      unlockedTitleIds: [
        ...currentProgress.unlockedTitleIds,
        ...newTitles.map((item) => item.id),
      ],
    );

    return GamificationUpdateResult(
      progress: updated,
      xpAwarded: xpReward,
      questXpReward: xpReward,
      questCompletedAt: completedAt,
      wasDuplicateQuest: false,
      newlyUnlockedBadges: newBadges,
      newlyUnlockedTitles: newTitles,
      didLevelUp: level.currentLevel > previousLevel,
      previousLevel: previousLevel,
      currentLevel: level.currentLevel,
    );
  }

  static Map<String, int> getBasicStats({
    required GamificationProgress progress,
    required DateTime now,
  }) {
    final level = getLevelProgress(progress.totalXp);
    return {
      'totalXp': progress.totalXp,
      'currentLevel': level.currentLevel,
      'currentStreak': getEffectiveCurrentStreak(progress: progress, now: now),
      'bestStreak': progress.bestStreak,
      'completedQuestCount': progress.completedQuestCount,
      'badgesUnlocked': progress.unlockedBadgeIds.length,
    };
  }

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static int _dayDifference(String from, String to) {
    final fromDate = DateTime.parse('${from}T00:00:00Z');
    final toDate = DateTime.parse('${to}T00:00:00Z');
    return toDate.difference(fromDate).inDays;
  }
}
