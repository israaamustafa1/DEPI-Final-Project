import 'package:depi_final_project/features/gamification/data/models/gamification_models.dart';
import 'package:depi_final_project/features/gamification/data/services/gamification_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression tests for the existing (unchanged) Gamification rules.
void main() {
  GamificationUpdateResult award(
    GamificationProgress progress,
    String id,
    int xp,
    DateTime at,
  ) => GamificationService.awardQuestCompletion(
    currentProgress: progress,
    questId: id,
    xpReward: xp,
    completedAt: at,
  );

  test('uses the supplied xpReward and unlocks first_launch', () {
    final r = award(const GamificationProgress(), 'q1', 30, DateTime(2026, 1, 1));
    expect(r.progress.totalXp, 30);
    expect(r.xpAwarded, 30);
    expect(r.newlyUnlockedBadges.map((b) => b.id), ['first_launch']);
  });

  test('same-day quests do not raise the streak twice', () {
    var p = award(const GamificationProgress(), 'a', 10, DateTime(2026, 1, 1, 9)).progress;
    p = award(p, 'b', 10, DateTime(2026, 1, 1, 20)).progress;
    expect(p.currentStreak, 1);
  });

  test('next consecutive day adds one, a gap resets, best is kept', () {
    var p = award(const GamificationProgress(), 'a', 10, DateTime(2026, 1, 1)).progress;
    p = award(p, 'b', 10, DateTime(2026, 1, 2)).progress;
    p = award(p, 'c', 10, DateTime(2026, 1, 3)).progress;
    expect(p.currentStreak, 3);
    expect(p.bestStreak, 3);
    p = award(p, 'd', 10, DateTime(2026, 1, 6)).progress;
    expect(p.currentStreak, 1);
    expect(p.bestStreak, 3);
  });

  test('an older completion cannot rewind the streak', () {
    var p = award(const GamificationProgress(), 'a', 10, DateTime(2026, 1, 5)).progress;
    p = award(p, 'b', 10, DateTime(2026, 1, 6)).progress;
    final r = award(p, 'old', 10, DateTime(2026, 1, 1));
    expect(r.progress.currentStreak, 2);
    expect(r.progress.lastActiveDate, '2026-01-06');
  });

  test('level thresholds and level-up detection', () {
    expect(GamificationService.getLevelProgress(199).currentLevel, 1);
    expect(GamificationService.getLevelProgress(200).currentLevel, 2);
    final r = award(const GamificationProgress(totalXp: 190), 'q', 20, DateTime(2026, 1, 1));
    expect(r.didLevelUp, isTrue);
    expect(r.currentLevel, 2);
    expect(r.newlyUnlockedTitles.map((t) => t.name), ['Moon Walker']);
  });
  test('reaching exactly 200 XP unlocks Level 2', () {
  final r = award(
    const GamificationProgress(totalXp: 190),
    'q-exact-level-up',
    10,
    DateTime(2026, 1, 1),
  );

  expect(r.progress.totalXp, 200);
  expect(r.xpAwarded, 10);
  expect(r.didLevelUp, isTrue);
  expect(r.previousLevel, 1);
  expect(r.currentLevel, 2);
  expect(
    r.newlyUnlockedTitles.map((t) => t.name),
    contains('Moon Walker'),
  );
});
}
