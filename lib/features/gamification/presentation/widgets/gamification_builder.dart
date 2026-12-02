import 'package:depi_final_project/utils/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/gamification_cubit.dart';
import '../../cubit/gamification_state.dart';
import '../gamification_view_data.dart';

/// Turns the [GamificationCubit] state into loading / error / ready UI so
/// every screen handles those states the same way.
class GamificationBuilder extends StatelessWidget {
  const GamificationBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, GamificationViewData data)
  builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GamificationCubit, GamificationState>(
      builder: (context, state) {
        final progress = state.progress;
        if (progress != null) {
          return builder(context, GamificationViewData.from(progress));
        }
        if (state.status == GamificationStatus.error) {
          return _ErrorView(message: state.errorMessage);
        }
        return const Center(
          child: CircularProgressIndicator(color: AppColors.tertiaryColor),
        );
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.errorColor,
            ),
            const SizedBox(height: 16),
            const Text(
              "We couldn't load your progress",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: uid == null
                  ? null
                  : () => context.read<GamificationCubit>().loadProgress(uid),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
