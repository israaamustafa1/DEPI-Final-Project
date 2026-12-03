import 'package:depi_final_project/features/auth/data/services/auth_service.dart';
import 'package:depi_final_project/features/quests/cubit/quest_cubit.dart';
import 'package:depi_final_project/features/quests/cubit/quest_state.dart';
import 'package:depi_final_project/features/quests/data/model/quest_model.dart';
import 'package:depi_final_project/features/quests/presentation/screens/create_quest_screen.dart';
import 'package:depi_final_project/features/quests/presentation/screens/quest_details_screen.dart';
import 'package:depi_final_project/features/quests/presentation/widgets/quest_card.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  void _open(BuildContext context, Widget screen) {
    final cubit = context.read<QuestCubit>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(value: cubit, child: screen),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.tertiaryColor),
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

  void _showAccountSheet(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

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
                  color: AppColors.whiteColor,
                ),
              ),
              if (user?.email != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    user!.email!,
                    style: TextStyle(
                      color: AppColors.whiteColor.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              const Gap(12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.errorColor,
                ),
                title: const Text(
                  'Sign out',
                  style: TextStyle(color: AppColors.whiteColor),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _confirmLogout(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceContainerColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Log out?',
            style: TextStyle(
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Are you sure you want to log out of your account?',
            style: TextStyle(color: AppColors.offWhite),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.outlineColor),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Log out',
                style: TextStyle(
                  color: AppColors.errorColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !context.mounted) return;

    try {
      await AuthService().logout();
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: ${e.message ?? e.code}'),
          backgroundColor: AppColors.errorColor,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong while logging out.'),
          backgroundColor: AppColors.errorColor,
        ),
      );
    }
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
            return const Center(child: CircularProgressIndicator());
          }

          final active = state.quests.where((q) => !q.isCompleted).toList();

          final completed = state.quests.where((q) => q.isCompleted).toList()
            ..sort(
              (a, b) => (b.completedAt ?? b.dueDate).compareTo(
                a.completedAt ?? a.dueDate,
              ),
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
                ...active.map((quest) => _item(context, quest)),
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
                  ...completed.map((quest) => _item(context, quest)),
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
          _open(context, const CreateQuestScreen());
        },
        child: const Icon(Icons.add, color: AppColors.whiteColor, size: 30),
      ),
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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

              _open(context, QuestDetailsScreen(questId: quest.id));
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
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {
            _showComingSoon(context, 'Notifications');
          },
          icon: const Icon(
            Icons.notifications_none,
            color: AppColors.whiteColor,
            size: 24,
          ),
        ),
        const Gap(4),
        GestureDetector(
          onTap: () => _showAccountSheet(context),
          child: const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryColor,
            child: Icon(Icons.person, color: AppColors.whiteColor, size: 20),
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
      padding: EdgeInsets.symmetric(vertical: 70, horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_outlined, color: AppColors.tertiaryColor, size: 56),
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
            style: TextStyle(color: AppColors.outlineColor, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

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
              style: const TextStyle(color: AppColors.offWhite),
            ),
            const Gap(16),
            MainButtons(text: 'Retry', width: 140, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
