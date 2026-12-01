import '../data/models/gamification_models.dart';
import '../data/services/gamification_service.dart';

/// Formats an integer with thousands separators (e.g. 12450 -> 12,450).
String formatNumber(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

enum BadgeFilter { all, unlocked, locked }

/// Display model for one badge. Unlock state comes from the persisted
/// `unlockedBadgeIds`; the unlocking rules stay in [GamificationService].
class BadgeView {
  final BadgeDefinition definition;
  final bool isUnlocked;

  /// Current value toward the requirement (clamped to [target]).
  final int current;

  /// Requirement value, or `null` if the definition has no numeric condition.
  final int? target;

  const BadgeView({
    required this.definition,
    required this.isUnlocked,
    required this.current,
    required this.target,
  });

  double get fraction {
    if (isUnlocked) return 1;
    final goal = target;
    if (goal == null || goal <= 0) return 0;
    return (current / goal).clamp(0.0, 1.0).toDouble();
  }
}

/// Display model for one level title.
class TitleView {
  final TitleDefinition definition;
  final bool isUnlocked;

  /// `true` for the highest title the user has unlocked.
  final bool isCurrent;

  const TitleView({
    required this.definition,
    required this.isUnlocked,
    required this.isCurrent,
  });
}

/// Read-only view of [GamificationProgress] for the UI. It only reads values
/// from the existing [GamificationService] / models; it never changes
/// progress and does not re-implement XP, streak or badge rules.
class GamificationViewData {
  final GamificationProgress progress;
  final LevelProgress level;
  final int currentStreak;
  final int bestStreak;
  final int completedQuests;
  final List<BadgeView> badges;
  final List<TitleView> titles;

  const GamificationViewData._({
    required this.progress,
    required this.level,
    required this.currentStreak,
    required this.bestStreak,
    required this.completedQuests,
    required this.badges,
    required this.titles,
  });

  /// Badge categories that are supported right now (Challenge and Social are
  /// deferred until those modules provide a data contract).
  static const List<BadgeCategory> supportedCategories = [
    BadgeCategory.quest,
    BadgeCategory.streak,
    BadgeCategory.level,
  ];

  factory GamificationViewData.from(
    GamificationProgress progress, {
    DateTime? now,
  }) {
    final level = GamificationService.getLevelProgress(progress.totalXp);
    final streak = GamificationService.getEffectiveCurrentStreak(
      progress: progress,
      now: now ?? DateTime.now(),
    );

    final badgeViews = GamificationService.badges
        .where(
          (badge) =>
              badge.isEnabled && supportedCategories.contains(badge.category),
        )
        .map((badge) {
          final unlocked = progress.unlockedBadgeIds.contains(badge.id);
          final int? goal;
          final int value;
          if (badge.requiredCompletedQuests != null) {
            goal = badge.requiredCompletedQuests;
            value = progress.completedQuestCount;
          } else if (badge.requiredBestStreak != null) {
            goal = badge.requiredBestStreak;
            value = progress.bestStreak;
          } else if (badge.requiredLevel != null) {
            goal = badge.requiredLevel;
            value = level.currentLevel;
          } else {
            goal = null;
            value = 0;
          }
          final shown = goal == null ? value : (unlocked || value > goal ? goal : value);
          return BadgeView(
            definition: badge,
            isUnlocked: unlocked,
            current: shown,
            target: goal,
          );
        })
        .toList(growable: false);

    final unlockedTitles = GamificationService.titles
        .where((title) => progress.unlockedTitleIds.contains(title.id))
        .toList(growable: false);
    TitleDefinition? current;
    for (final title in unlockedTitles) {
      if (current == null || title.requiredLevel > current.requiredLevel) {
        current = title;
      }
    }
    final currentTitleId = current?.id;
    final titleViews = GamificationService.titles
        .map(
          (title) => TitleView(
            definition: title,
            isUnlocked: progress.unlockedTitleIds.contains(title.id),
            isCurrent: currentTitleId == title.id,
          ),
        )
        .toList(growable: false);

    return GamificationViewData._(
      progress: progress,
      level: level,
      currentStreak: streak,
      bestStreak: progress.bestStreak,
      completedQuests: progress.completedQuestCount,
      badges: badgeViews,
      titles: titleViews,
    );
  }

  int get totalXp => progress.totalXp;
  int get currentLevel => level.currentLevel;
  int get maxLevel => GamificationService.levels.last.level;

  int get unlockedBadgeCount => badges.where((b) => b.isUnlocked).length;
  int get totalBadgeCount => badges.length;
  double get badgeCompletion =>
      totalBadgeCount == 0 ? 0 : unlockedBadgeCount / totalBadgeCount;

  List<BadgeView> badgesIn(BadgeCategory category) =>
      badges.where((b) => b.definition.category == category).toList();

  int get unlockedTitleCount => titles.where((t) => t.isUnlocked).length;
  int get totalTitleCount => titles.length;
  List<TitleView> get unlockedTitles =>
      titles.where((t) => t.isUnlocked).toList(growable: false);
  List<TitleView> get lockedTitles =>
      titles.where((t) => !t.isUnlocked).toList(growable: false);

  TitleView? get currentTitle {
    for (final title in titles) {
      if (title.isCurrent) return title;
    }
    return null;
  }

  /// The next title the user has not unlocked yet (lowest required level).
  TitleView? get nextTitle {
    for (final title in titles) {
      if (!title.isUnlocked) return title;
    }
    return null;
  }

  int _xpForLevel(int level) => GamificationService.levels
      .firstWhere((l) => l.level == level)
      .requiredTotalXp;

  /// Total XP still needed to reach the level of [nextTitle].
  int? get xpToNextTitle {
    final next = nextTitle;
    if (next == null) return null;
    final remaining = _xpForLevel(next.definition.requiredLevel) - totalXp;
    return remaining < 0 ? 0 : remaining;
  }

  /// 0..1 progress from the previous title milestone (or level 1) to
  /// [nextTitle].
  double? get nextTitleProgress {
    final next = nextTitle;
    if (next == null) return null;
    var startLevel = 1;
    for (final title in titles) {
      if (title.definition.requiredLevel < next.definition.requiredLevel &&
          title.definition.requiredLevel > startLevel) {
        startLevel = title.definition.requiredLevel;
      }
    }
    final start = _xpForLevel(startLevel);
    final end = _xpForLevel(next.definition.requiredLevel);
    if (end <= start) return 1;
    return ((totalXp - start) / (end - start)).clamp(0.0, 1.0).toDouble();
  }

  /// Label such as "450 / 1,000 XP", or a max-level message.
  String get levelXpLabel => level.isMaxLevel
      ? '${formatNumber(totalXp)} XP · MAX'
      : '${formatNumber(level.xpIntoCurrentLevel)} / '
            '${formatNumber(level.xpRequiredForNextLevel)} XP';

  int get progressPercent => (level.progressPercentage * 100).floor();
}
