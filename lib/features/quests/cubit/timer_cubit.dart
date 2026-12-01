
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

enum TimerStatus {
  idle,
  running,
  paused,
  finished,
}

class TimerState {
  final int remainingSeconds;
  final TimerStatus status;

  const TimerState({
    required this.remainingSeconds,
    required this.status,
  });

  String get formatted {
    final hours = remainingSeconds ~/ 3600;
    final minutes = (remainingSeconds % 3600) ~/ 60;
    final seconds = remainingSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}

class TimerCubit extends Cubit<TimerState> {
  TimerCubit({
    this.initialSeconds = 25 * 60,
    int? restoredSeconds,
    TimerStatus restoredStatus = TimerStatus.idle,
  })  : assert(initialSeconds > 0),
        assert((restoredSeconds ?? initialSeconds) >= 0),
        _restartSeconds = initialSeconds,
        super(
          TimerState(
            remainingSeconds: restoredSeconds ?? initialSeconds,
            status: restoredStatus == TimerStatus.running
                ? TimerStatus.paused
                : restoredStatus,
          ),
        );

  final int initialSeconds;

  Timer? _ticker;

  int _restartSeconds;

  bool get canReset =>
      state.status != TimerStatus.idle ||
      state.remainingSeconds != initialSeconds;

  void restore({
    required int remainingSeconds,
    required TimerStatus status,
  }) {
    _ticker?.cancel();

    final safeSeconds =
        remainingSeconds < 0 ? 0 : remainingSeconds;

    _restartSeconds =
        safeSeconds == 0 ? initialSeconds : safeSeconds;

    emit(
      TimerState(
        remainingSeconds: safeSeconds,
        status: safeSeconds == 0
            ? TimerStatus.finished
            : status == TimerStatus.running
                ? TimerStatus.paused
                : status,
      ),
    );
  }

  void start() {
    if (state.status != TimerStatus.idle) return;
    _run();
  }

  void pause() {
    if (state.status != TimerStatus.running) return;

    _ticker?.cancel();

    emit(
      TimerState(
        remainingSeconds: state.remainingSeconds,
        status: TimerStatus.paused,
      ),
    );
  }

  void resume() {
    if (state.status != TimerStatus.paused) return;
    _run();
  }

  void reset() {
    _ticker?.cancel();

    _restartSeconds = initialSeconds;

    emit(
      TimerState(
        remainingSeconds: initialSeconds,
        status: TimerStatus.idle,
      ),
    );
  }

  void restart() {
    _ticker?.cancel();

    emit(
      TimerState(
        remainingSeconds: _restartSeconds,
        status: TimerStatus.running,
      ),
    );

    _run();
  }

  void addTime({
    int hours = 0,
    int minutes = 0,
  }) {
    if (hours < 0 || minutes < 0 || minutes > 59) return;

    final addedSeconds = hours * 3600 + minutes * 60;

    if (addedSeconds <= 0) return;

    _restartSeconds += addedSeconds;

    final nextStatus = state.status == TimerStatus.finished
        ? TimerStatus.paused
        : state.status;

    emit(
      TimerState(
        remainingSeconds: state.remainingSeconds + addedSeconds,
        status: nextStatus,
      ),
    );
  }

  void _run() {
    _ticker?.cancel();

    if (state.remainingSeconds <= 0) return;

    emit(
      TimerState(
        remainingSeconds: state.remainingSeconds,
        status: TimerStatus.running,
      ),
    );

    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (isClosed) return;

        final next = state.remainingSeconds - 1;

        if (next <= 0) {
          _ticker?.cancel();

          emit(
            const TimerState(
              remainingSeconds: 0,
              status: TimerStatus.finished,
            ),
          );
        } else {
          emit(
            TimerState(
              remainingSeconds: next,
              status: TimerStatus.running,
            ),
          );
        }
      },
    );
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
