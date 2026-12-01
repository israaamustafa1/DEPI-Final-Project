import 'dart:async';

import 'package:depi_final_project/core/routes/routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/gamification_cubit.dart';
import '../cubit/gamification_state.dart';
import '../data/models/gamification_models.dart';
import 'level_up_dialog.dart';

/// App-level glue for Gamification. It must sit below a
/// `BlocProvider<GamificationCubit>`.
///
/// * Loads the signed-in user's progress (and clears it on sign-out).
/// * Shows the Level Up dialog when a completed Quest really raises the level,
///   from any screen. Each update result is celebrated at most once.
class GamificationHost extends StatefulWidget {
  const GamificationHost({
    super.key,
    required this.child,
    this.authStateChanges,
    this.navigatorKey,
  });

  final Widget child;

  /// Overridable for tests. Defaults to `FirebaseAuth.instance`.
  final Stream<User?>? authStateChanges;

  /// Overridable for tests. Defaults to the app's router navigator key.
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  State<GamificationHost> createState() => _GamificationHostState();
}

class _GamificationHostState extends State<GamificationHost> {
  StreamSubscription<User?>? _authSubscription;
  String? _activeUid;
  GamificationUpdateResult? _lastCelebrated;

  @override
  void initState() {
    super.initState();
    final stream =
        widget.authStateChanges ?? FirebaseAuth.instance.authStateChanges();
    _authSubscription = stream.listen(_onAuthChanged);
  }

  void _onAuthChanged(User? user) {
    if (!mounted) return;
    final cubit = context.read<GamificationCubit>();
    if (user == null) {
      _activeUid = null;
      cubit.reset();
    } else if (user.uid != _activeUid) {
      _activeUid = user.uid;
      cubit.loadProgress(user.uid);
    }
  }

  void _showLevelUp(GamificationUpdateResult result) {
    if (identical(_lastCelebrated, result)) return;
    _lastCelebrated = result;

    final key = widget.navigatorKey ?? navigatorKey;
    final overlayContext = key.currentState?.overlay?.context;
    if (overlayContext == null || !overlayContext.mounted) return;
    LevelUpDialog.show(overlayContext, result);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GamificationCubit, GamificationState>(
      listenWhen: (previous, current) {
        final update = current.lastUpdate;
        return update != null &&
            !identical(update, previous.lastUpdate) &&
            update.didLevelUp &&
            !update.wasDuplicateQuest;
      },
      listener: (context, state) => _showLevelUp(state.lastUpdate!),
      child: widget.child,
    );
  }
}
