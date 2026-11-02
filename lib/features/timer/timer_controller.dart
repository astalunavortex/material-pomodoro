import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'timer_phase.dart';
import '../../core/timer_settings.dart';

enum TimerStatus { idle, running, paused }

class PomodoroTimerController extends ChangeNotifier {
  final TimerSettings settings;

  TimerPhase phase = TimerPhase.work;
  TimerStatus status = TimerStatus.idle;

  int completedWorkSessions = 0;

  TimerPhase? justCompletedPhase;

  late Duration remaining;

  DateTime? _endAt;
  Timer? _ticker;

  PomodoroTimerController({required this.settings}) {
    remaining = settings.workDuration;
    settings.addListener(_onSettingsChanged);
  }

  Duration get phaseDuration {
    switch (phase) {
      case TimerPhase.work:
        return settings.workDuration;
      case TimerPhase.shortBreak:
        return settings.shortBreakDuration;
      case TimerPhase.longBreak:
        return settings.longBreakDuration;
    }
  }

  double get progress {
    final total = phaseDuration.inMilliseconds;

    if (total <= 0) {
      return 0;
    }

    return (remaining.inMilliseconds / total).clamp(0.0, 1.0);
  }

  String get formattedRemaining {
    String two(int value) {
      return value.toString().padLeft(2, '0');
    }

    final minutes = remaining.inMinutes;
    final seconds = remaining.inSeconds % 60;

    return '${two(minutes)}:${two(seconds)}';
  }

  void toggleStartPause() {
    if (status == TimerStatus.running) {
      pause();
    } else {
      start();
    }
  }

  void start() {
    if (status == TimerStatus.running) {
      return;
    }

    if (remaining <= Duration.zero) {
      remaining = phaseDuration;
    }

    _endAt = DateTime.now().add(remaining);
    status = TimerStatus.running;

    _startTicker();
    notifyListeners();
  }

  void pause() {
    if (status != TimerStatus.running) {
      return;
    }

    _updateRemaining();
    _stopTicker();

    status = TimerStatus.paused;
    notifyListeners();
  }

  void resetCycle() {
    _stopTicker();

    phase = TimerPhase.work;
    completedWorkSessions = 0;
    remaining = settings.workDuration;
    status = TimerStatus.idle;
    justCompletedPhase = null;

    notifyListeners();
  }

  void skipPhase() {
    final currentPhase = phase;

    _stopTicker();

    if (currentPhase == TimerPhase.work) {
      completedWorkSessions = math.min(
        completedWorkSessions + 1,
        settings.sessionsBeforeLongBreak,
      );
    }

    phase = _nextPhaseAfter(currentPhase);

    if (currentPhase == TimerPhase.longBreak) {
      completedWorkSessions = 0;
    }

    remaining = phaseDuration;
    status = TimerStatus.idle;
    justCompletedPhase = null;

    notifyListeners();
  }

  void consumePhaseCompletedNotification() {
    if (justCompletedPhase == null) {
      return;
    }

    justCompletedPhase = null;
    notifyListeners();
  }

  void _onSettingsChanged() {
    switch (status) {
      case TimerStatus.running:
        return;
      case TimerStatus.idle:
        remaining = phaseDuration;
        break;
      case TimerStatus.paused:
        if (remaining > phaseDuration) {
          remaining = phaseDuration;
        }
        break;
    }

    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();

    _ticker = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _endAt = null;
  }

  void _onTick(Timer timer) {
    if (status != TimerStatus.running) {
      return;
    }

    _updateRemaining();

    if (remaining <= Duration.zero) {
      _completePhase();
    } else {
      notifyListeners();
    }
  }

  void _updateRemaining() {
    final endAt = _endAt;

    if (endAt == null) {
      return;
    }

    final difference = endAt.difference(DateTime.now());

    remaining = difference.isNegative ? Duration.zero : difference;
  }

  void _completePhase() {
    final completedPhase = phase;

    _stopTicker();

    if (completedPhase == TimerPhase.work) {
      completedWorkSessions = math.min(
        completedWorkSessions + 1,
        settings.sessionsBeforeLongBreak,
      );
    }

    justCompletedPhase = completedPhase;

    phase = _nextPhaseAfter(completedPhase);

    if (completedPhase == TimerPhase.longBreak) {
      completedWorkSessions = 0;
    }

    remaining = phaseDuration;
    status = TimerStatus.idle;

    notifyListeners();
  }

  TimerPhase _nextPhaseAfter(TimerPhase completedPhase) {
    switch (completedPhase) {
      case TimerPhase.work:
        if (completedWorkSessions >= settings.sessionsBeforeLongBreak) {
          return TimerPhase.longBreak;
        }

        return TimerPhase.shortBreak;

      case TimerPhase.shortBreak:
        return TimerPhase.work;

      case TimerPhase.longBreak:
        return TimerPhase.work;
    }
  }

  @override
  void dispose() {
    settings.removeListener(_onSettingsChanged);
    _ticker?.cancel();
    super.dispose();
  }
}
