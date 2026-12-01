import 'package:depi_final_project/core/constant/app_images.dart';
import 'package:depi_final_project/core/routes/navigation.dart';
import 'package:depi_final_project/core/routes/routes.dart';
import 'package:depi_final_project/features/auth/data/services/auth_service.dart';
import 'package:depi_final_project/features/gamification/cubit/gamification_cubit.dart';
import 'package:depi_final_project/features/gamification/presentation/gamification_view_data.dart';
import 'package:depi_final_project/features/gamification/presentation/widgets/cosmic_background.dart';
import 'package:depi_final_project/features/gamification/presentation/widgets/cosmic_card.dart';
import 'package:depi_final_project/features/gamification/presentation/widgets/cosmic_progress_bar.dart';
import 'package:depi_final_project/features/gamification/presentation/widgets/gamification_builder.dart';
import 'package:depi_final_project/features/gamification/presentation/widgets/stat_tile.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/dashboard_user_cubit.dart';

/// Screen 1: Home Dashboard. Shows the signed-in user's real Gamification data.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardUserCubit()..load(),
      child: Scaffold(
        body: CosmicBackground(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: const Column(
                  children: [
                    _TopBar(),
                    Expanded(child: _DashboardBody()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                AppImages.logoWithIcon,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
          ),
          BlocBuilder<DashboardUserCubit, DashboardUserState>(
            builder: (context, state) {
              return Semantics(
                button: true,
                label: 'Account menu',
                child: GestureDetector(
                  onTap: () => _showAccountSheet(context, state.user),
                  child: Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.secondaryColor,
                          AppColors.primaryContainerColor,
                        ],
                      ),
                      border: Border.all(color: AppColors.tertiaryColor),
                    ),
                    child: Text(
                      state.user?.initial ?? '?',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showAccountSheet(BuildContext context, DashboardUser? user) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user?.displayName ?? 'Your account',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (user?.email != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    user!.email!,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                  ),
                ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.errorColor,
                ),
                title: const Text('Sign out'),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  // Existing auth service; the router redirects to Welcome
                  // once FirebaseAuth reports the user as signed out.
                  await AuthService().logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  Future<void> _refresh(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await context.read<GamificationCubit>().loadProgress(uid);
  }

  @override
  Widget build(BuildContext context) {
    return GamificationBuilder(
      builder: (context, data) {
        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const _Greeting(),
              const SizedBox(height: 20),
              _LevelCard(data: data),
              const SizedBox(height: 16),
              PairRow(
                left: StatTile(
                  label: 'STREAK',
                  value: '${data.currentStreak} '
                      '${data.currentStreak == 1 ? 'Day' : 'Days'}',
                  caption: 'Best ${data.bestStreak}',
                  icon: Icons.local_fire_department_rounded,
                  accent: true,
                ),
                right: StatTile(
                  label: 'COMPLETED',
                  value: formatNumber(data.completedQuests),
                  caption: data.completedQuests == 1
                      ? 'Quest finished'
                      : 'Quests finished',
                  icon: Icons.task_alt_rounded,
                ),
              ),
              const SizedBox(height: 16),
              if (data.completedQuests == 0)
                const _EmptyJourneyCard()
              else
                _RecentActivityCard(data: data),
              const SizedBox(height: 16),
              _NextTitleCard(data: data),
              const SizedBox(height: 28),
              const Text(
                'Your Progress',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _NavTile(
                icon: Icons.insights_rounded,
                title: 'Statistics',
                subtitle: '${formatNumber(data.totalXp)} XP earned',
                onTap: () => pushTo(context, Routes.statistics),
              ),
              const SizedBox(height: 12),
              _NavTile(
                icon: Icons.military_tech_rounded,
                title: 'Badge Collection',
                subtitle:
                    '${data.unlockedBadgeCount} of ${data.totalBadgeCount} unlocked',
                onTap: () => pushTo(context, Routes.badges),
              ),
              const SizedBox(height: 12),
              _NavTile(
                icon: Icons.workspace_premium_rounded,
                title: 'Level Rewards',
                subtitle:
                    '${data.unlockedTitleCount} of ${data.totalTitleCount} titles unlocked',
                onTap: () => pushTo(context, Routes.levelRewards),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return BlocBuilder<DashboardUserCubit, DashboardUserState>(
      builder: (context, state) {
        final name = state.user?.firstName;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                name == null ? 'Welcome back' : 'Welcome back, $name',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${_months[now.month - 1]} ${now.day}',
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.data});

  final GamificationViewData data;

  @override
  Widget build(BuildContext context) {
    final title = data.currentTitle?.definition.name;
    final level = data.level;
    return CosmicCard(
      gradient: CosmicCard.heroGradient,
      borderColor: AppColors.tertiaryColor.withValues(alpha: 0.4),
      glow: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? 'Level ${data.currentLevel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatNumber(data.totalXp)} total XP',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.tertiaryColor.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  'LV ${data.currentLevel}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  level.isMaxLevel
                      ? 'Max level reached'
                      : 'XP to Level ${data.currentLevel + 1}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ),
              Text(
                data.levelXpLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          CosmicProgressBar(value: level.progressPercentage),
        ],
      ),
    );
  }
}

class _EmptyJourneyCard extends StatelessWidget {
  const _EmptyJourneyCard();

  @override
  Widget build(BuildContext context) {
    return CosmicCard(
      child: Row(
        children: [
          const Icon(
            Icons.rocket_launch_rounded,
            color: AppColors.tertiaryColor,
            size: 32,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your journey begins here',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'Complete your first quest to earn XP, start a streak and '
                  'unlock badges.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentActivityCard extends StatelessWidget {
  const _RecentActivityCard({required this.data});

  final GamificationViewData data;

  @override
  Widget build(BuildContext context) {
    final last = data.progress.lastActiveDate;
    final unlockedIds = data.progress.unlockedBadgeIds;
    final latestBadge = unlockedIds.isEmpty
        ? null
        : data.badges
              .where((b) => b.definition.id == unlockedIds.last)
              .firstOrNull;
    return CosmicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent progress',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _InfoRow(
            icon: Icons.event_available_rounded,
            text: last == null
                ? 'No quest activity yet'
                : 'Last quest completed on $last',
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.military_tech_rounded,
            text: latestBadge == null
                ? 'No badges unlocked yet'
                : 'Latest badge: ${latestBadge.definition.name}',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.tertiaryColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
          ),
        ),
      ],
    );
  }
}

class _NextTitleCard extends StatelessWidget {
  const _NextTitleCard({required this.data});

  final GamificationViewData data;

  @override
  Widget build(BuildContext context) {
    final next = data.nextTitle;
    return CosmicCard(
      onTap: () => pushTo(context, Routes.levelRewards),
      child: next == null
          ? Row(
              children: [
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.warningColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'All titles unlocked. You are a Galactic Legend!',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            )
          : Column(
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
                          fontSize: 16,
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
                CosmicProgressBar(value: data.nextTitleProgress ?? 0),
                const SizedBox(height: 8),
                Text(
                  '${formatNumber(data.xpToNextTitle ?? 0)} XP to go',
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

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CosmicCard(
      onTap: onTap,
      radius: 20,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primaryContainerColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.tertiaryColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.outlineColor,
          ),
        ],
      ),
    );
  }
}
