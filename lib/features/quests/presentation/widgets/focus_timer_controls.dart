
import 'package:depi_final_project/features/quests/cubit/timer_cubit.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class FocusTimerControls extends StatelessWidget {
  const FocusTimerControls({
    super.key,
    required this.status,
    required this.isEnabled,
    required this.canReset,
    required this.canRestart,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onReset,
    required this.onRestart,
  });

  final TimerStatus status;
  final bool isEnabled;
  final bool canReset;
  final bool canRestart;

  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onReset;
  final VoidCallback onRestart;

  Widget _btn(
    String text,
    VoidCallback onTap, {
    required bool enabled,
    Color bg = AppColors.surfaceContainerColor,
    Color textColor = AppColors.whiteColor,
    Color? border,
  }) {
    return Expanded(
      child: IgnorePointer(
        ignoring: !enabled,
        child: Opacity(
          opacity: enabled ? 1 : 0.35,
          child: MainButtons(
            text: text,
            height: 44,
            bRadius: 12,
            bgColor: bg,
            textColor: textColor,
            borderColor: border,
            onPressed: onTap,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final idle = status == TimerStatus.idle;
    final running = status == TimerStatus.running;
    final paused = status == TimerStatus.paused;

    final outline = AppColors.outlineColor.withValues(alpha: 0.4);

    return Column(
      children: [
        Row(
          children: [
            _btn(
              'Start',
              onStart,
              enabled: idle && isEnabled,
              bg: AppColors.primaryColor,
            ),
            const Gap(8),
            _btn(
              'Pause',
              onPause,
              enabled: running && isEnabled,
            ),
            const Gap(8),
            _btn(
              'Resume',
              onResume,
              enabled: paused && isEnabled,
              bg: AppColors.primaryColor,
            ),
          ],
        ),
        const Gap(8),
        Row(
          children: [
            _btn(
              'Reset',
              onReset,
              enabled: canReset && isEnabled,
              bg: Colors.transparent,
              textColor: AppColors.outlineColor,
              border: outline,
            ),
            const Gap(8),
            _btn(
              'Restart',
              onRestart,
              enabled: canRestart && isEnabled,
              bg: Colors.transparent,
              textColor: AppColors.outlineColor,
              border: outline,
            ),
          ],
        ),
      ],
    );
  }
}
