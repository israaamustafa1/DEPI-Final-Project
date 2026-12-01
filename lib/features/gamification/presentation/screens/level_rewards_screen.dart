import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

import '../gamification_view_data.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/cosmic_card.dart';
import '../widgets/cosmic_header.dart';
import '../widgets/cosmic_progress_bar.dart';
import '../widgets/gamification_builder.dart';

/// Screen 4: Level Rewards. Titles only: no coins, items, avatars or shop.
class LevelRewardsScreen extends StatelessWidget {
  const LevelRewardsScreen({super.key});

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
                  const CosmicHeader(title: 'Level Rewards'),
                  Expanded(
                    child: GamificationBuilder(
                      builder: (context, data) => _TitlesList(data: data),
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

IconData _iconForTitle(String id) => switch (id) {
  'moon_walker' => Icons.nightlight_round,
  'space_explorer' => Icons.travel_explore_rounded,
  'cosmic_voyager' => Icons.rocket_launch_rounded,
  'nebula_guardian' => Icons.shield_rounded,
  'galactic_legend' => Icons.auto_awesome_rounded,
  _ => Icons.workspace_premium_rounded,
};

class _TitlesList extends StatelessWidget {
  const _TitlesList({required this.data});

  final GamificationViewData data;

  @override
  Widget build(BuildContext context) {
    final unlocked = data.unlockedTitles;
    final locked = data.lockedTitles;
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
              Text(
                'CURRENT RANK',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.2,
                  color: AppColors.tertiaryColor.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      'Level ${data.currentLevel}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      level.isMaxLevel
                          ? 'Max level'
                          : '${formatNumber(level.xpRemaining)} XP to LV ${data.currentLevel + 1}',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              if (data.currentTitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  data.currentTitle!.definition.name,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              CosmicProgressBar(value: level.progressPercentage),
            ],
          ),
        ),
        if (data.nextTitle != null) ...[
          const SizedBox(height: 16),
          _NextTitleProgress(data: data),
        ],
        const SizedBox(height: 24),
        const _SectionLabel('UNLOCKED TITLES'),
        const SizedBox(height: 10),
        if (unlocked.isEmpty)
          CosmicCard(
            radius: 20,
            child: Text(
              'No titles unlocked yet. Reach Level '
              '${locked.isEmpty ? '' : locked.first.definition.requiredLevel} '
              'to earn your first one.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
            ),
          )
        else
          for (final title in unlocked) ...[
            _TitleTile(title: title),
            const SizedBox(height: 10),
          ],
        if (locked.isNotEmpty) ...[
          const SizedBox(height: 14),
          const _SectionLabel('UPCOMING TITLES'),
          const SizedBox(height: 10),
          for (final title in locked) ...[
            _TitleTile(title: title),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w600,
        color: AppColors.tertiaryColor,
      ),
    );
  }
}

class _NextTitleProgress extends StatelessWidget {
  const _NextTitleProgress({required this.data});

  final GamificationViewData data;

  @override
  Widget build(BuildContext context) {
    final next = data.nextTitle!;
    return CosmicCard(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Next title: ${next.definition.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'LV ${next.definition.requiredLevel}',
                style: const TextStyle(
                  color: AppColors.tertiaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CosmicProgressBar(value: data.nextTitleProgress ?? 0, height: 8),
          const SizedBox(height: 8),
          Text(
            '${formatNumber(data.xpToNextTitle ?? 0)} XP until Level '
            '${next.definition.requiredLevel}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleTile extends StatelessWidget {
  const _TitleTile({required this.title});

  final TitleView title;

  @override
  Widget build(BuildContext context) {
    final unlocked = title.isUnlocked;
    final definition = title.definition;
    return Semantics(
      key: ValueKey('title-${definition.name}'),
      label:
          '${definition.name}, requires level ${definition.requiredLevel}, '
          '${unlocked ? 'unlocked' : 'locked'}',
      child: CosmicCard(
        radius: 20,
        borderColor: unlocked
            ? AppColors.tertiaryColor.withValues(alpha: 0.5)
            : null,
        child: Opacity(
          opacity: unlocked ? 1 : 0.6,
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: unlocked
                      ? AppColors.primaryContainerColor
                      : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _iconForTitle(definition.id),
                  color: unlocked ? AppColors.tertiaryColor : Colors.white70,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      definition.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      unlocked
                          ? 'Unlocked at LV ${definition.requiredLevel}'
                          : 'Unlocks at LV ${definition.requiredLevel}',
                      style: TextStyle(
                        fontSize: 13,
                        color: unlocked
                            ? AppColors.tertiaryColor
                            : Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                    if (title.isCurrent) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryColor.withValues(
                            alpha: 0.3,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'CURRENT TITLE',
                          style: TextStyle(fontSize: 10, letterSpacing: 1),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                unlocked ? Icons.check_circle_rounded : Icons.lock_rounded,
                color: unlocked ? AppColors.successColor : Colors.white54,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
