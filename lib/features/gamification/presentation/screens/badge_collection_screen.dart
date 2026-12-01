import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

import '../../data/models/gamification_models.dart';
import '../gamification_view_data.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/cosmic_card.dart';
import '../widgets/cosmic_header.dart';
import '../widgets/cosmic_progress_bar.dart';
import '../widgets/gamification_builder.dart';
import '../widgets/hexagon_badge.dart';

/// Screen 3: Badge Collection (Quest, Streak and Level badges).
class BadgeCollectionScreen extends StatelessWidget {
  const BadgeCollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  const CosmicHeader(title: 'Badge Collection'),
                  Expanded(
                    child: GamificationBuilder(
                      builder: (context, data) => _BadgeList(data: data),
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

class _BadgeList extends StatefulWidget {
  const _BadgeList({required this.data});

  final GamificationViewData data;

  @override
  State<_BadgeList> createState() => _BadgeListState();
}

class _BadgeListState extends State<_BadgeList> {
  BadgeFilter _filter = BadgeFilter.all;

  static const _sections = [
    (BadgeCategory.quest, 'Quest Badges', Icons.flag_rounded),
    (
      BadgeCategory.streak,
      'Streak Badges',
      Icons.local_fire_department_rounded,
    ),
    (BadgeCategory.level, 'Level Badges', Icons.trending_up_rounded),
  ];

  bool _matches(BadgeView badge) => switch (_filter) {
    BadgeFilter.all => true,
    BadgeFilter.unlocked => badge.isUnlocked,
    BadgeFilter.locked => !badge.isUnlocked,
  };

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final unlocked = data.unlockedBadgeCount;
    final total = data.totalBadgeCount;

    final sections = <Widget>[];
    for (final (category, label, icon) in _sections) {
      final all = data.badgesIn(category);
      final visible = all.where(_matches).toList(growable: false);
      if (visible.isEmpty) continue;
      sections.add(
        _SectionTitle(
          label: label,
          icon: icon,
          count: '${all.where((b) => b.isUnlocked).length} / ${all.length}',
        ),
      );
      sections.add(_BadgeGrid(badges: visible));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        CosmicCard(
          gradient: CosmicCard.heroGradient,
          borderColor: AppColors.tertiaryColor.withValues(alpha: 0.4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Cosmic Mastery',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    '$unlocked / $total',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Earn badges through quests, streaks and levels.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 12),
              CosmicProgressBar(value: data.badgeCompletion),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _FilterBar(
          selected: _filter,
          allCount: total,
          unlockedCount: unlocked,
          lockedCount: total - unlocked,
          onChanged: (value) => setState(() => _filter = value),
        ),
        const SizedBox(height: 8),
        if (sections.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Text(
              _filter == BadgeFilter.unlocked
                  ? 'No badges unlocked yet.\nComplete a quest to earn your first one!'
                  : 'Every badge is unlocked. Amazing!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
            ),
          )
        else
          ...sections,
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.allCount,
    required this.unlockedCount,
    required this.lockedCount,
    required this.onChanged,
  });

  final BadgeFilter selected;
  final int allCount;
  final int unlockedCount;
  final int lockedCount;
  final ValueChanged<BadgeFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      (BadgeFilter.all, 'All ($allCount)'),
      (BadgeFilter.unlocked, 'Unlocked ($unlockedCount)'),
      (BadgeFilter.locked, 'Locked ($lockedCount)'),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerColor.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outlineColor.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          for (final (filter, label) in items)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(filter),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: filter == selected
                        ? AppColors.primaryColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: filter == selected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.label,
    required this.icon,
    required this.count,
  });

  final String label;
  final IconData icon;
  final String count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.tertiaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            count,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}

/// Responsive grid: 2 columns on phones, 3 on wide screens. Each row is as
/// tall as its tallest card, so large text scales never overflow.
class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({required this.badges});

  final List<BadgeView> badges;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        final rows = <Widget>[];
        for (var start = 0; start < badges.length; start += columns) {
          final cells = <Widget>[];
          for (var i = 0; i < columns; i++) {
            if (i > 0) cells.add(const SizedBox(width: 12));
            final index = start + i;
            cells.add(
              Expanded(
                child: index < badges.length
                    ? _BadgeCard(badge: badges[index])
                    : const SizedBox.shrink(),
              ),
            );
          }
          if (rows.isNotEmpty) rows.add(const SizedBox(height: 12));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: cells,
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

IconData _iconForBadge(String id) => switch (id) {
  'first_launch' => Icons.rocket_launch_rounded,
  'star_explorer' => Icons.travel_explore_rounded,
  'quest_master' => Icons.military_tech_rounded,
  'spark' => Icons.bolt_rounded,
  'flame_keeper' => Icons.local_fire_department_rounded,
  'eternal_flame' => Icons.whatshot_rounded,
  'rising_star' => Icons.trending_up_rounded,
  'galactic_elite' => Icons.workspace_premium_rounded,
  _ => Icons.emoji_events_rounded,
};

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge});

  final BadgeView badge;

  @override
  Widget build(BuildContext context) {
    final unlocked = badge.isUnlocked;
    final definition = badge.definition;
    return Semantics(
      label:
          '${definition.name}, ${unlocked ? 'unlocked' : 'locked'}. '
          '${definition.description}',
      child: CosmicCard(
        radius: 20,
        glow: unlocked,
        borderColor: unlocked
            ? AppColors.tertiaryColor.withValues(alpha: 0.55)
            : null,
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
        child: Opacity(
          opacity: unlocked ? 1 : 0.7,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HexagonBadge(
                icon: _iconForBadge(definition.id),
                unlocked: unlocked,
              ),
              const SizedBox(height: 10),
              Text(
                definition.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                definition.description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.65),
                ),
              ),
              const Spacer(),
              const SizedBox(height: 10),
              if (unlocked)
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: AppColors.successColor,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Unlocked',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.successColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              else if (badge.target != null) ...[
                CosmicProgressBar(value: badge.fraction, height: 6),
                const SizedBox(height: 6),
                Text(
                  '${badge.current} / ${badge.target}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ] else
                Text(
                  'Locked',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
