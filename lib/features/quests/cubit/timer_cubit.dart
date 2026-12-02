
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
    int? restoredSessionSeconds,
    DateTime? restoredEndTime,
  })  : assert(initialSeconds > 0),
        _sessionSeconds = restoredSessionSeconds ?? initialSeconds,
        super(
          _createInitialState(
            initialSeconds: initialSeconds,
            restoredSeconds: restoredSeconds,
            restoredStatus: restoredStatus,
            restoredEndTime: restoredEndTime,
          ),
        ) {
    if (state.status == TimerStatus.running) {
      _endTime = restoredEndTime;
      _startTicker();
    }
  }

  final int initialSeconds;

  Timer? _ticker;

  int _sessionSeconds;

  DateTime? _endTime;

  DateTime? get endTime => _endTime;

  int get sessionSeconds => _sessionSeconds;

  bool get canReset =>
      state.status != TimerStatus.idle ||
      state.remainingSeconds != _sessionSeconds;

  static TimerState _createInitialState({
    required int initialSeconds,
    required int? restoredSeconds,
    required TimerStatus restoredStatus,
    required DateTime? restoredEndTime,
  }) {
    final seconds = (restoredSeconds ?? initialSeconds).clamp(
      0,
      2147483647,
    );

    if (restoredStatus == TimerStatus.running &&
        restoredEndTime != null) {
      final remaining = _calculateRemaining(restoredEndTime);

      return TimerState(
        remainingSeconds: remaining,
        status: remaining == 0
            ? TimerStatus.finished
            : TimerStatus.running,
      );
    }

    return TimerState(
      remainingSeconds: seconds,
      status: seconds == 0
          ? TimerStatus.finished
          : restoredStatus == TimerStatus.running
              ? TimerStatus.paused
              : restoredStatus,
    );
  }

  static int _calculateRemaining(DateTime endTime) {
    final difference = endTime.difference(DateTime.now());

    if (difference.inMilliseconds <= 0) return 0;

    return (difference.inMilliseconds / 1000).ceil();
  }

  int _currentRemaining() {
    if (state.status == TimerStatus.running && _endTime != null) {
      return _calculateRemaining(_endTime!);
    }

    return state.remainingSeconds;
  }

  void restore({
    required int remainingSeconds,
    required TimerStatus status,
    DateTime? endTime,
    int? sessionSeconds,
  }) {
    _ticker?.cancel();
    _ticker = null;

    _endTime = null;

    if (sessionSeconds != null && sessionSeconds > 0) {
      _sessionSeconds = sessionSeconds;
    }

    final safeSeconds = remainingSeconds < 0 ? 0 : remainingSeconds;

    if (status == TimerStatus.running && endTime != null) {
      final actualRemaining = _calculateRemaining(endTime);

      if (actualRemaining == 0) {
        emit(
          const TimerState(
            remainingSeconds: 0,
            status: TimerStatus.finished,
          ),
        );
        return;
      }

      _endTime = endTime;

      emit(
        TimerState(
          remainingSeconds: actualRemaining,
          status: TimerStatus.running,
        ),
      );

      _startTicker();
      return;
    }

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

    final remaining = _currentRemaining();

    _ticker?.cancel();
    _ticker = null;
    _endTime = null;

    emit(
      TimerState(
        remainingSeconds: remaining,
        status: remaining == 0
            ? TimerStatus.finished
            : TimerStatus.paused,
      ),
    );
  }

  void resume() {
    if (state.status != TimerStatus.paused) return;
    _run();
  }

  void reset() {
    _ticker?.cancel();
    _ticker = null;
    _endTime = null;

    emit(
      TimerState(
        remainingSeconds: _sessionSeconds,
        status: TimerStatus.idle,
      ),
    );
  }

  void restart() {
    _ticker?.cancel();
    _ticker = null;

    if (_sessionSeconds <= 0) return;

    _endTime = DateTime.now().add(
      Duration(seconds: _sessionSeconds),
    );

    emit(
      TimerState(
        remainingSeconds: _sessionSeconds,
        status: TimerStatus.running,
      ),
    );

    _startTicker();
  }

  void addTime({
    int hours = 0,
    int minutes = 0,
  }) {
    if (hours < 0 || minutes < 0 || minutes > 59) return;

    final addedSeconds = hours * 3600 + minutes * 60;

    if (addedSeconds <= 0) return;

    final currentRemaining = _currentRemaining();

    _sessionSeconds += addedSeconds;

    if (state.status == TimerStatus.running && _endTime != null) {
      _endTime = _endTime!.add(
        Duration(seconds: addedSeconds),
      );

      emit(
        TimerState(
          remainingSeconds: currentRemaining + addedSeconds,
          status: TimerStatus.running,
        ),
      );

      return;
    }

    final nextStatus = state.status == TimerStatus.finished
        ? TimerStatus.paused
        : state.status;

    emit(
      TimerState(
        remainingSeconds: currentRemaining + addedSeconds,
        status: nextStatus,
      ),
    );
  }

  void updateDuration({
    required int durationSeconds,
    required int remainingSeconds,
    required TimerStatus status,
  }) {
    if (durationSeconds <= 0) return;

    _ticker?.cancel();
    _ticker = null;
    _endTime = null;

    _sessionSeconds = durationSeconds;

    final safeRemaining = remainingSeconds < 0
        ? 0
        : remainingSeconds;

    emit(
      TimerState(
        remainingSeconds: safeRemaining,
        status: safeRemaining == 0
            ? TimerStatus.finished
            : status == TimerStatus.running
                ? TimerStatus.paused
                : status,
      ),
    );
  }

  void refresh() {
    if (state.status != TimerStatus.running || _endTime == null) {
      return;
    }

    _updateFromEndTime();
  }

  void _run() {
    if (state.remainingSeconds <= 0) return;

    _endTime = DateTime.now().add(
      Duration(seconds: state.remainingSeconds),
    );

    emit(
      TimerState(
        remainingSeconds: state.remainingSeconds,
        status: TimerStatus.running,
      ),
    );

    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();

    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (isClosed) return;
        _updateFromEndTime();
      },
    );
  }

  void _updateFromEndTime() {
    if (_endTime == null) return;

    final remaining = _calculateRemaining(_endTime!);

    if (remaining <= 0) {
      _ticker?.cancel();
      _ticker = null;
      _endTime = null;

      emit(
        const TimerState(
          remainingSeconds: 0,
          status: TimerStatus.finished,
        ),
      );

      return;
    }

    if (remaining != state.remainingSeconds) {
      emit(
        TimerState(
          remainingSeconds: remaining,
          status: TimerStatus.running,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
