import 'package:depi_final_project/features/gamification/data/models/gamification_models.dart';
import 'package:depi_final_project/features/gamification/presentation/gamification_view_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatNumber', () {
    test('adds thousands separators', () {
      expect(formatNumber(0), '0');
      expect(formatNumber(999), '999');
      expect(formatNumber(1000), '1,000');
      expect(formatNumber(12450), '12,450');
      expect(formatNumber(1234567), '1,234,567');
    });
  });

  group('GamificationViewData', () {
    final now = DateTime(2026, 12, 1);

    test('empty progress: level 1, nothing unlocked, 8 badges, 5 titles', () {
      final data = GamificationViewData.from(
        const GamificationProgress(),
        now: now,
      );
      expect(data.currentLevel, 1);
      expect(data.currentStreak, 0);
      expect(data.unlockedBadgeCount, 0);
      expect(data.totalBadgeCount, 8);
      expect(data.totalTitleCount, 5);
      expect(data.currentTitle, isNull);
      expect(data.nextTitle!.definition.name, 'Moon Walker');
      expect(data.badges.every((b) => !b.isUnlocked), isTrue);
    });

    test('mid-game progress is read from existing models', () {
      final data = GamificationViewData.from(
        const GamificationProgress(
          totalXp: 700,
          currentStreak: 3,
          bestStreak: 3,
          lastActiveDate: '2026-12-01',
          completedQuestCount: 10,
          unlockedBadgeIds: [
            'first_launch',
            'star_explorer',
            'spark',
            'rising_star',
          ],
          unlockedTitleIds: ['moon_walker', 'space_explorer'],
        ),
        now: now,
      );

      expect(data.currentLevel, 3);
      expect(data.currentStreak, 3);
      expect(data.unlockedBadgeCount, 4);
      expect(data.currentTitle!.definition.name, 'Space Explorer');
      expect(data.nextTitle!.definition.name, 'Cosmic Voyager');
      expect(data.xpToNextTitle, 400); // level 5 starts at 1100 XP
      expect(data.nextTitleProgress, closeTo((700 - 450) / (1100 - 450), 1e-9));
      expect(data.unlockedTitles.length, 2);
      expect(data.lockedTitles.length, 3);

      final questMaster = data.badges.firstWhere(
        (b) => b.definition.id == 'quest_master',
      );
      expect(questMaster.isUnlocked, isFalse);
      expect(questMaster.current, 10);
      expect(questMaster.target, 25);
      expect(questMaster.fraction, closeTo(0.4, 1e-9));
    });

    test('streak is shown as 0 after a missed day', () {
      final data = GamificationViewData.from(
        const GamificationProgress(
          currentStreak: 5,
          bestStreak: 5,
          lastActiveDate: '2026-11-20',
        ),
        now: now,
      );
      expect(data.currentStreak, 0);
      expect(data.bestStreak, 5);
    });

    test('all titles unlocked at max progress', () {
      final data = GamificationViewData.from(
        const GamificationProgress(
          totalXp: 12350,
          unlockedTitleIds: [
            'moon_walker',
            'space_explorer',
            'cosmic_voyager',
            'nebula_guardian',
            'galactic_legend',
          ],
        ),
        now: now,
      );
      expect(data.level.isMaxLevel, isTrue);
      expect(data.nextTitle, isNull);
      expect(data.nextTitleProgress, isNull);
      expect(data.currentTitle!.definition.name, 'Galactic Legend');
    });

    test('only Quest, Streak and Level badges are exposed', () {
      final data = GamificationViewData.from(const GamificationProgress());
      expect(
        data.badges.map((b) => b.definition.category).toSet(),
        {BadgeCategory.quest, BadgeCategory.streak, BadgeCategory.level},
      );
    });
  });
}
