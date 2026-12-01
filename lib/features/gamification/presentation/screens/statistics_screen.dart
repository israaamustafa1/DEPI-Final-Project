import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

import '../../data/models/gamification_models.dart';
import '../gamification_view_data.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/cosmic_card.dart';
import '../widgets/cosmic_header.dart';
import '../widgets/cosmic_progress_bar.dart';
import '../widgets/gamification_builder.dart';
import '../widgets/stat_tile.dart';

/// Screen 2: Statistics. Only real Gamification data is shown; there is no
/// weekly XP chart because the module stores no per-day XP history.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  const CosmicHeader(title: 'Statistics'),
                  Expanded(
                    child: GamificationBuilder(
                      builder: (context, data) => _StatisticsList(data: data),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatisticsList extends StatelessWidget {
  const _StatisticsList({required this.data});

  final GamificationViewData data;

  @override
  Widget build(BuildContext context) {
    final level = data.level;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        CosmicCard(
          gradient: CosmicCard.heroGradient,
          borderColor: AppColors.tertiaryColor.withValues(alpha: 0.4),
          glow: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Level',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'LV ${data.currentLevel}',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Total Earned XP',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            formatNumber(data.totalXp),
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CosmicProgressBar(value: level.progressPercentage),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      level.isMaxLevel
                          ? 'Max level reached'
                          : '${data.levelXpLabel} to LV ${data.currentLevel + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  Text(
                    '${data.progressPercent}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PairRow(
          left: StatTile(
            label: 'Completed',
            value: formatNumber(data.completedQuests),
            caption: data.completedQuests == 1
                ? 'Quest finished'
                : 'Quests finished',
            icon: Icons.task_alt_rounded,
          ),
          right: StatTile(
            label: 'Streak',
            value:
                '${data.currentStreak} ${data.currentStreak == 1 ? 'Day' : 'Days'}',
            caption: 'Best: ${data.bestStreak} '
                '${data.bestStreak == 1 ? 'Day' : 'Days'}',
            icon: Icons.local_fire_department_rounded,
            accent: true,
          ),
        ),
        const SizedBox(height: 12),
        PairRow(
          left: StatTile(
            label: 'Badges',
            value: '${data.unlockedBadgeCount} / ${data.totalBadgeCount}',
            caption: 'Unlocked',
            icon: Icons.military_tech_rounded,
          ),
          right: StatTile(
            label: 'Titles',
            value: '${data.unlockedTitleCount} / ${data.totalTitleCount}',
            caption: 'Unlocked',
            icon: Icons.workspace_premium_rounded,
          ),
        ),
        const SizedBox(height: 12),
        PairRow(
          left: StatTile(
            label: 'Next level',
            value: level.isMaxLevel ? 'MAX' : '${data.currentLevel + 1}',
            caption: level.isMaxLevel
                ? 'Highest level reached'
                : '${formatNumber(level.xpRemaining)} XP remaining',
            icon: Icons.trending_up_rounded,
          ),
          right: StatTile(
            label: 'Next title',
            value: data.nextTitle?.definition.name ?? 'All unlocked',
            caption: data.nextTitle == null
                ? 'Every title earned'
                : 'at Level ${data.nextTitle!.definition.requiredLevel}',
            icon: Icons.stars_rounded,
          ),
        ),
        const SizedBox(height: 24),
        _BadgeProgressCard(data: data),
        const SizedBox(height: 16),
        CosmicCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Level Journey',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    'LV ${data.currentLevel} of ${data.maxLevel}',
                    style: const TextStyle(
                      color: AppColors.tertiaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CosmicProgressBar(value: data.currentLevel / data.maxLevel),
            ],
          ),
        ),
      ],
    );
  }
}

class _BadgeProgressCard extends StatelessWidget {
  const _BadgeProgressCard({required this.data});

  final GamificationViewData data;

  static const _labels = {
    BadgeCategory.quest: 'Quest badges',
    BadgeCategory.streak: 'Streak badges',
    BadgeCategory.level: 'Level badges',
  };

  @override
  Widget build(BuildContext context) {
    return CosmicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Badge Progress',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${(data.badgeCompletion * 100).floor()}%',
                style: const TextStyle(
                  color: AppColors.tertiaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          for (final category in GamificationViewData.supportedCategories)
            _categoryRow(category),
        ],
      ),
    );
  }

  Widget _categoryRow(BadgeCategory category) {
    final badges = data.badgesIn(category);
    if (badges.isEmpty) return const SizedBox.shrink();
    final unlocked = badges.where((b) => b.isUnlocked).length;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _labels[category] ?? category.name,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
              Text(
                '$unlocked / ${badges.length}',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          CosmicProgressBar(value: unlocked / badges.length, height: 8),
        ],
      ),
    );
  }
}
