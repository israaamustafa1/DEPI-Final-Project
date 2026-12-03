
import 'dart:async';

import 'package:depi_final_project/features/quests/cubit/quest_cubit.dart';
import 'package:depi_final_project/features/quests/cubit/quest_state.dart';
import 'package:depi_final_project/features/quests/cubit/timer_cubit.dart';
import 'package:depi_final_project/features/quests/data/model/quest_model.dart';
import 'package:depi_final_project/features/quests/data/services/timer_storage.dart';
import 'package:depi_final_project/features/quests/presentation/screens/create_quest_screen.dart';
import 'package:depi_final_project/features/quests/presentation/screens/quest_completed_screen.dart';
import 'package:depi_final_project/features/quests/presentation/widgets/focus_timer_controls.dart';
import 'package:depi_final_project/features/quests/presentation/widgets/status_chip.dart';
import 'package:depi_final_project/features/quests/presentation/widgets/xp_badge.dart';
import 'package:depi_final_project/features/quests/utils/quest_formatters.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class QuestDetailsScreen extends StatefulWidget {
  const QuestDetailsScreen({super.key, required this.questId});

  final String questId;

  @override
  State<QuestDetailsScreen> createState() => _QuestDetailsScreenState();
}

class _QuestDetailsScreenState extends State<QuestDetailsScreen> {
  bool _isCompleting = false;
  bool _hasNavigatedToCompletion = false;

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = context.read<QuestCubit>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete quest?',
          style: TextStyle(color: AppColors.whiteColor),
        ),
        content: const Text(
          'This quest will be permanently deleted. This action cannot be undone.',
          style: TextStyle(color: AppColors.offWhite),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.errorColor),
            ),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      await TimerStorage.clear(widget.questId);
      cubit.deleteQuest(widget.questId);
    }
  }

  Future<void> _edit(BuildContext context, QuestModel quest) async {
    final cubit = context.read<QuestCubit>();
    final timer = context.read<TimerCubit>();

    if (timer.state.status == TimerStatus.running) {
      timer.pause();
    }

    await TimerStorage.save(
      questId: quest.id,
      remainingSeconds: timer.state.remainingSeconds,
      status: timer.state.status.name,
      sessionSeconds: timer.sessionSeconds,
    );

    await cubit.saveTimerState(
      questId: quest.id,
      remainingSeconds: timer.state.remainingSeconds,
      timerStatus: timer.state.status.name,
    );

    if (!context.mounted) return;

    final updatedDuration = await Navigator.push<int?>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: CreateQuestScreen(quest: quest),
        ),
      ),
    );

    if (!context.mounted || updatedDuration == null) return;

    await TimerStorage.clear(quest.id);

    if (!context.mounted || timer.isClosed) return;

    final durationSeconds = updatedDuration * 60;

    timer.updateDuration(
      durationSeconds: durationSeconds,
      remainingSeconds: durationSeconds,
      status: TimerStatus.idle,
    );

    await TimerStorage.save(
      questId: quest.id,
      remainingSeconds: durationSeconds,
      status: TimerStatus.idle.name,
      sessionSeconds: durationSeconds,
    );

    await cubit.saveTimerState(
      questId: quest.id,
      remainingSeconds: durationSeconds,
      timerStatus: TimerStatus.idle.name,
    );
  }

  Future<void> _completeQuest(BuildContext context) async {
    if (_isCompleting || _hasNavigatedToCompletion) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Complete quest?',
          style: TextStyle(color: AppColors.whiteColor),
        ),
        content: const Text(
          'Are you sure you want to complete this quest and claim its XP?',
          style: TextStyle(color: AppColors.offWhite),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Complete',
              style: TextStyle(color: AppColors.tertiaryColor),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    setState(() {
      _isCompleting = true;
    });

    context.read<QuestCubit>().completeQuest(widget.questId);
  }

  void _handleCompletion(
    BuildContext context,
    QuestActionSuccess state,
    QuestModel? quest,
  ) {
    if (_hasNavigatedToCompletion) return;

    final result = state.completionResult;

    if (result == null) {
      setState(() {
        _isCompleting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not get the quest completion result.'),
        ),
      );
      return;
    }

    if (result.alreadyCompleted) {
      setState(() {
        _isCompleting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This quest has already been completed.')),
      );
      return;
    }

    _hasNavigatedToCompletion = true;

    TimerStorage.clear(widget.questId);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (completionContext) => QuestCompletedScreen(
          questTitle: quest?.title ?? 'Quest Completed',
          xpEarned: result.xpEarned,
          level: result.level,
          currentLevelXp: result.currentLevelXp,
          xpForNextLevel: result.xpForNextLevel,
          leveledUp: result.leveledUp,
          onContinue: () {
            Navigator.pop(completionContext);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initialQuest = context.read<QuestCubit>().questById(widget.questId);

    return BlocProvider(
      create: (_) => TimerCubit(
        initialSeconds: (initialQuest?.durationMinutes ?? 25) * 60,
      ),
      child: BlocListener<QuestCubit, QuestState>(
        listener: (context, state) {
          if (state is QuestActionSuccess) {
            if (state.action == QuestAction.delete) {
              Navigator.pop(context);
            } else if (state.action == QuestAction.complete) {
              final completedQuest =
                  context.read<QuestCubit>().questById(widget.questId) ??
                  initialQuest;

              _handleCompletion(context, state, completedQuest);
            }
          } else if (state is QuestActionError) {
            if (mounted && _isCompleting) {
              setState(() {
                _isCompleting = false;
              });
            }

            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: BlocBuilder<QuestCubit, QuestState>(
          builder: (context, state) {
            final quest =
                context.read<QuestCubit>().questById(widget.questId) ??
                initialQuest;

            if (quest == null) {
              return Scaffold(
                backgroundColor: AppColors.surfaceColor,
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/background.png',
                      fit: BoxFit.cover,
                    ),
                    const Center(
                      child: Text(
                        'Quest not found.',
                        style: TextStyle(
                          color: AppColors.whiteColor,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              backgroundColor: AppColors.surfaceColor,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: const Text(
                  'Quest Details',
                  style: TextStyle(
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                iconTheme: const IconThemeData(color: AppColors.whiteColor),
                actions: [
                  IconButton(
                    tooltip: 'Edit quest',
                    onPressed: quest.isCompleted
                        ? null
                        : () => _edit(context, quest),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Delete quest',
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.errorColor,
                    ),
                  ),
                  const Gap(8),
                ],
              ),
              extendBodyBehindAppBar: true,
              body: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/background.png',
                    fit: BoxFit.cover,
                  ),
                  SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _InfoCard(quest: quest),
                          const Gap(18),
                          _FocusTimerCard(quest: quest),
                          const Gap(24),
                          if (!quest.isCompleted)
                            MainButtons(
                              text: _isCompleting
                                  ? 'Completing...'
                                  : 'Complete Quest',
                              height: 52,
                              bRadius: 16,
                              bgColor: AppColors.primaryColor,
                              textColor: AppColors.whiteColor,
                              onPressed: _isCompleting
                                  ? () {}
                                  : () => _completeQuest(context),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerColor
                                    .withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.tertiaryColor,
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: AppColors.tertiaryColor,
                                  ),
                                  Gap(8),
                                  Text(
                                    'Quest Completed',
                                    style: TextStyle(
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.quest});

  final QuestModel quest;

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(
      color: AppColors.outlineColor,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerColor.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.secondaryColor.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          XpBadge(xp: quest.xp),
          if (quest.isOverdue) ...[
            const Gap(14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.errorColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.errorColor.withValues(alpha: 0.6),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.errorColor,
                    size: 22,
                  ),
                  Gap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Deadline has passed!',
                          style: TextStyle(
                            color: AppColors.errorColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Gap(4),
                        Text(
                          'This quest is overdue. You can still complete or delete it.',
                          style: TextStyle(
                            color: AppColors.offWhite,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Gap(14),
          Text(
            quest.title,
            style: const TextStyle(
              color: AppColors.whiteColor,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (quest.description.isNotEmpty) ...[
            const Gap(8),
            Text(
              quest.description,
              style: const TextStyle(
                color: AppColors.offWhite,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ],
          const Gap(16),
          Divider(color: AppColors.outlineColor.withValues(alpha: 0.3)),
          const Gap(8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Due Date', style: labelStyle),
                    const Gap(6),
                    Text(
                      QuestFormatters.dueDetails(quest.dueDate),
                      style: const TextStyle(
                        color: AppColors.whiteColor,
                        fontSize: 13,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Status', style: labelStyle),
                    const Gap(6),
                    StatusChip(status: quest.status),
                  ],
                ),
              ),
            ],
          ),
          const Gap(16),
          Row(
            children: [
              const Icon(
                Icons.timer_outlined,
                color: AppColors.tertiaryColor,
                size: 18,
              ),
              const Gap(8),
              const Text(
                'Quest Duration:',
                style: TextStyle(
                  color: AppColors.outlineColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(6),
              Text(
                '${quest.durationMinutes ~/ 60}h '
                '${quest.durationMinutes % 60}m',
                style: const TextStyle(
                  color: AppColors.whiteColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FocusTimerCard extends StatefulWidget {
  const _FocusTimerCard({required this.quest});

  final QuestModel quest;

  @override
  State<_FocusTimerCard> createState() => _FocusTimerCardState();
}

class _FocusTimerCardState extends State<_FocusTimerCard>
    with WidgetsBindingObserver {
  final _hoursController = TextEditingController();
  final _minutesController = TextEditingController();

  TimerCubit? _timerCubit;
  QuestCubit? _questCubit;

  Timer? _localSaveTimer;

  bool _didInitialize = false;
  bool _isRestoring = true;

  DateTime _lastFirestoreSave = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_didInitialize) return;
    _didInitialize = true;

    _timerCubit = context.read<TimerCubit>();
    _questCubit = context.read<QuestCubit>();

    WidgetsBinding.instance.addObserver(this);

    _restoreTimer();

    // Save locally every five seconds.
    _localSaveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_isRestoring) {
        _persistTimer();
      }
    });
  }

  Future<void> _restoreTimer() async {
    final timer = _timerCubit;
    if (timer == null) return;

    try {
      final localSeconds = await TimerStorage.getRemainingSeconds(
        widget.quest.id,
      );

      final localStatus = await TimerStorage.getStatus(widget.quest.id);

      final localEndTime = await TimerStorage.getEndTime(widget.quest.id);

      final localSessionSeconds = await TimerStorage.getSessionSeconds(
        widget.quest.id,
      );

      if (!mounted) return;

      final seconds = localSeconds ?? widget.quest.remainingSeconds;

      final savedStatus = localStatus ?? widget.quest.timerStatus;

      final status = TimerStatus.values.firstWhere(
        (value) => value.name == savedStatus,
        orElse: () => TimerStatus.idle,
      );

      timer.restore(
        remainingSeconds: seconds,
        status: status,
        endTime: localEndTime,
        sessionSeconds:
            localSessionSeconds ?? widget.quest.durationMinutes * 60,
      );
    } catch (_) {
      if (!mounted) return;

      timer.restore(
        remainingSeconds: widget.quest.remainingSeconds,
        status: TimerStatus.paused,
        sessionSeconds: widget.quest.durationMinutes * 60,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRestoring = false;
        });
      }
    }

    if (mounted) {
      await _persistTimer(forceFirestore: true);
    }
  }

  Future<void> _persistTimer({bool forceFirestore = false}) async {
    final timer = _timerCubit;
    final questCubit = _questCubit;

    if (timer == null || timer.isClosed || _isRestoring) return;

    final currentState = timer.state;

    try {
      await TimerStorage.save(
        questId: widget.quest.id,
        remainingSeconds: currentState.remainingSeconds,
        status: currentState.status.name,
        endTime: timer.endTime,
        sessionSeconds: timer.sessionSeconds,
      );
    } catch (_) {
      // Local storage failure should not stop the timer.
    }

    if (questCubit == null || !questCubit.isLoggedIn) return;

    final now = DateTime.now();

    final shouldSaveFirestore =
        forceFirestore || now.difference(_lastFirestoreSave).inSeconds >= 30;

    if (!shouldSaveFirestore) return;

    _lastFirestoreSave = now;

    await questCubit.saveTimerState(
      questId: widget.quest.id,
      remainingSeconds: currentState.remainingSeconds,
      timerStatus: currentState.status.name,
    );
  }

  void _performTimerAction(VoidCallback action) {
    if (_isRestoring || widget.quest.isCompleted) return;

    action();

    _persistTimer(forceFirestore: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      // Do not pause the timer.
      // Save its actual end time so it keeps counting in the background.
      _persistTimer(forceFirestore: true);
    }

    if (state == AppLifecycleState.resumed) {
      final timer = _timerCubit;

      if (timer != null && !timer.isClosed) {
        timer.refresh();
        _persistTimer(forceFirestore: true);
      }
    }
  }

  @override
  void didUpdateWidget(covariant _FocusTimerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _localSaveTimer?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    _persistTimer(forceFirestore: true);

    _hoursController.dispose();
    _minutesController.dispose();

    super.dispose();
  }

  Future<void> _startTimer(TimerCubit timer) async {
    if (widget.quest.isCompleted || _isRestoring) return;

    if (widget.quest.status == QuestStatus.pending) {
      final updated = await _questCubit!.updateStatus(
        widget.quest.id,
        QuestStatus.inProgress,
      );

      if (!mounted || !updated) return;
    }

    if (!mounted) return;

    timer.start();

    await _persistTimer(forceFirestore: true);
  }

  Future<void> _addTime(TimerCubit timer) async {
    if (widget.quest.isCompleted || _isRestoring) return;

    final hoursText = _hoursController.text.trim();
    final minutesText = _minutesController.text.trim();

    final hours = hoursText.isEmpty ? 0 : int.tryParse(hoursText);
    final minutes = minutesText.isEmpty ? 0 : int.tryParse(minutesText);

    if (hours == null ||
        minutes == null ||
        hours < 0 ||
        minutes < 0 ||
        minutes > 59 ||
        (hours == 0 && minutes == 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter valid hours and minutes (0-59), greater than zero.',
          ),
        ),
      );
      return;
    }

    final addedMinutes = (hours * 60) + minutes;
    final previousState = timer.state;
    final previousEndTime = timer.endTime;
    final previousSessionSeconds = timer.sessionSeconds;

    timer.addTime(hours: hours, minutes: minutes);

    try {
      final questCubit = _questCubit;

      if (questCubit == null || !questCubit.isLoggedIn) {
        throw Exception('You must be logged in to add quest time.');
      }

      await questCubit.addQuestTime(
        questId: widget.quest.id,
        addedMinutes: addedMinutes,
        remainingSeconds: timer.state.remainingSeconds,
        timerStatus: timer.state.status.name,
      );

      if (!context.mounted) return;

      await TimerStorage.save(
        questId: widget.quest.id,
        remainingSeconds: timer.state.remainingSeconds,
        status: timer.state.status.name,
        endTime: timer.endTime,
        sessionSeconds: timer.sessionSeconds,
      );

      if (!context.mounted) return;

      _hoursController.clear();
      _minutesController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Time added successfully.')),
      );
    } catch (e) {
      if (!timer.isClosed) {
        timer.restore(
          remainingSeconds: previousState.remainingSeconds,
          status: previousState.status,
          endTime: previousEndTime,
          sessionSeconds: previousSessionSeconds,
        );
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }

  Widget _timeInput({
    required String hint,
    required TextEditingController controller,
    required bool enabled,
  }) {
    return Expanded(
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: false,
          signed: false,
        ),
        style: const TextStyle(color: AppColors.whiteColor, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.outlineColor,
            fontSize: 12,
          ),
          filled: true,
          fillColor: AppColors.surfaceColor,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.outlineColor.withValues(alpha: 0.4),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.outlineColor.withValues(alpha: 0.4),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.tertiaryColor),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timer = context.read<TimerCubit>();
    final outline = AppColors.outlineColor.withValues(alpha: 0.4);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerColor.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: outline),
      ),
      child: BlocBuilder<TimerCubit, TimerState>(
        builder: (context, t) {
          final completed = widget.quest.isCompleted;

          return Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Focus Timer',
                    style: TextStyle(
                      color: AppColors.whiteColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Manual confirm required',
                    style: TextStyle(
                      color: AppColors.outlineColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const Gap(16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: outline),
                ),
                child: Text(
                  _isRestoring ? '--:--' : t.formatted,
                  style: TextStyle(
                    color: t.status == TimerStatus.finished
                        ? AppColors.tertiaryColor
                        : AppColors.whiteColor,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                    letterSpacing: 2,
                  ),
                ),
              ),
              const Gap(16),
              FocusTimerControls(
                status: t.status,
                isEnabled: !completed && !_isRestoring,
                canReset: timer.canReset,
                canRestart: t.status != TimerStatus.idle,
                onStart: () => _startTimer(timer),
                onPause: () => _performTimerAction(timer.pause),
                onResume: () => _performTimerAction(timer.resume),
                onReset: () => _performTimerAction(timer.reset),
                onRestart: () => _performTimerAction(timer.restart),
              ),
              const Gap(20),
              Divider(color: outline),
              const Gap(12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Need more time?',
                  style: TextStyle(
                    color: AppColors.whiteColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Gap(10),
              Row(
                children: [
                  _timeInput(
                    hint: 'Hours',
                    controller: _hoursController,
                    enabled: !completed && !_isRestoring,
                  ),
                  const Gap(10),
                  _timeInput(
                    hint: 'Minutes',
                    controller: _minutesController,
                    enabled: !completed && !_isRestoring,
                  ),
                  const Gap(10),
                  Opacity(
                    opacity: completed || _isRestoring ? 0.4 : 1,
                    child: IgnorePointer(
                      ignoring: completed || _isRestoring,
                      child: SizedBox(
                        height: 48,
                        child: MainButtons(
                          text: 'Add',
                          width: 75,
                          height: 48,
                          bRadius: 12,
                          bgColor: AppColors.primaryColor,
                          onPressed: () => _addTime(timer),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Adding time will not complete your quest or award XP.',
                  style: TextStyle(color: AppColors.outlineColor, fontSize: 11),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
