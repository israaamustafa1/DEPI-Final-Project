
import 'package:depi_final_project/features/quests/cubit/quest_cubit.dart';
import 'package:depi_final_project/features/quests/cubit/quest_state.dart';
import 'package:depi_final_project/features/quests/data/model/quest_model.dart';
import 'package:depi_final_project/features/quests/presentation/screens/create_quest_screen.dart';
import 'package:depi_final_project/features/quests/presentation/screens/quest_details_screen.dart';
import 'package:depi_final_project/features/quests/presentation/widgets/quest_card.dart';
import 'package:depi_final_project/features/challenges/screens/challenge_notifications_screen.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gap/gap.dart';

class MyQuestsScreen extends StatelessWidget {
  const MyQuestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QuestCubit()..loadQuests(),
      child: const _MyQuestsView(),
    );
  }
}

class _MyQuestsView extends StatelessWidget {
  const _MyQuestsView();

  // Opens a screen while keeping the existing QuestCubit available.
  void _open(BuildContext context, Widget screen) {
    final cubit = context.read<QuestCubit>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: screen,
        ),
      ),
    );
  }

  // Temporary until Notifications and Profile screens are ready.
  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: AppColors.tertiaryColor,
              ),
              const Gap(10),
              Expanded(
                child: Text(
                  '$feature is coming soon!',
                  style: const TextStyle(
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.surfaceContainerColor,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),

      body: BlocBuilder<QuestCubit, QuestState>(
        buildWhen: (_, state) =>
            state is QuestListLoading ||
            state is QuestListLoaded ||
            state is QuestListError,
        builder: (context, state) {
          if (state is QuestListError) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context.read<QuestCubit>().loadQuests(),
            );
          }

          if (state is! QuestListLoaded) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final active =
              state.quests.where((q) => !q.isCompleted).toList();

          final completed =
              state.quests.where((q) => q.isCompleted).toList()
                ..sort(
                  (a, b) => (b.completedAt ?? b.dueDate)
                      .compareTo(a.completedAt ?? a.dueDate),
                );

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            children: [
              const Text(
                'My Quests',
                style: TextStyle(
                  color: AppColors.whiteColor,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const Gap(16),

              if (state.quests.isEmpty)
                const _EmptyView()
              else ...[
                ...active.map(
                  (quest) => _item(context, quest),
                ),

                if (completed.isNotEmpty) ...[
                  const Gap(8),

                  const Text(
                    'COMPLETED',
                    style: TextStyle(
                      color: AppColors.outlineColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),

                  const Gap(12),

                  ...completed.map(
                    (quest) => _item(context, quest),
                  ),
                ],
              ],
            ],
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryColor,
        shape: const CircleBorder(),
        onPressed: () {
          _open(
            context,
            const CreateQuestScreen(),
          );
        },
        child: const Icon(
          Icons.add,
          color: AppColors.whiteColor,
          size: 30,
        ),
      ),

      // Bottom navigation is now provided by MainShellScaffold.
    );
  }

  Widget _item(BuildContext context, QuestModel quest) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (quest.isOverdue) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: AppColors.errorColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.errorColor.withValues(alpha: 0.5),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.errorColor,
                    size: 16,
                  ),
                  Gap(6),
                  Text(
                    'OVERDUE · Deadline passed',
                    style: TextStyle(
                      color: AppColors.errorColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],

          QuestCard(
            quest: quest,
            onTap: () {
              if (quest.isCompleted) return;

              _open(
                context,
                QuestDetailsScreen(questId: quest.id),
              );
            },
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      titleSpacing: 20,

      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.secondaryColor.withValues(alpha: 0.5),
              ),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: AppColors.tertiaryColor,
              size: 20,
            ),
          ),

          const Gap(10),

          const Text(
            'RAVEX',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),

      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {
            final currentUser = FirebaseAuth.instance.currentUser;

            if (currentUser == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Please log in to view notifications',
                  ),
                ),
              );
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChallengeNotificationsScreen(
                  currentUserId: currentUser.uid,
                ),
              ),
            );
          },
          icon: const Icon(
            Icons.notifications_none,
            color: AppColors.whiteColor,
            size: 24,
          ),
        ),

        const Gap(4),

        IconButton(
          tooltip: 'Profile',
          onPressed: () {
            _showComingSoon(context, 'Profile');
          },
          icon: const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryColor,
            child: Icon(
              Icons.person,
              color: AppColors.whiteColor,
              size: 20,
            ),
          ),
        ),

        const Gap(12),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        vertical: 70,
        horizontal: 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flag_outlined,
            color: AppColors.tertiaryColor,
            size: 56,
          ),

          Gap(16),

          Text(
            'No quests yet',
            style: TextStyle(
              color: AppColors.whiteColor,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),

          Gap(8),

          Text(
            'Tap + to create your first quest and start earning XP.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.outlineColor,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.errorColor,
              size: 48,
            ),

            const Gap(12),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.offWhite,
              ),
            ),

            const Gap(16),

            MainButtons(
              text: 'Retry',
              width: 140,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
