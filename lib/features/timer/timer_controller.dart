import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/app_settings.dart';
import '../../core/notification_service.dart';
import '../../core/settings_store.dart';
import '../../core/timer_settings.dart';
import 'timer_phase.dart';

enum TimerStatus { idle, running, paused }

class PomodoroTimerController extends ChangeNotifier
    with WidgetsBindingObserver {
  final TimerSettings settings;
  final AppSettings appSettings;
  final NotificationService notifications;

  static const String _stateKey = 'timer_state';

  TimerPhase phase = TimerPhase.work;
  TimerStatus status = TimerStatus.idle;

  int completedWorkSessions = 0;

  TimerPhase? justCompletedPhase;

  late Duration remaining;

  DateTime? _endAt;
  Timer? _ticker;
  Locale? _lastLocale;
  Color? _lastAccent;

  PomodoroTimerController({
    required this.settings,
    required this.appSettings,
    required this.notifications,
  }) {
    remaining = settings.workDuration;
    _lastLocale = appSettings.locale;
    _lastAccent = appSettings.accentColor;

    settings.addListener(_onSettingsChanged);
    appSettings.addListener(_onAppSettingsChanged);
    WidgetsBinding.instance.addObserver(this);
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

  Future<void> initialize() async {
    final data = await SettingsStore.read();
    final raw = data[_stateKey];

    if (raw is! Map) {
      await notifications.cancelAll();
      return;
    }

    final phaseName = raw['phase'];
    if (phaseName is String) {
      phase = TimerPhase.values.firstWhere(
        (element) => element.name == phaseName,
        orElse: () => TimerPhase.work,
      );
    }

    final completed = raw['completedWorkSessions'];
    if (completed is int) {
      completedWorkSessions = completed.clamp(
        0,
        settings.sessionsBeforeLongBreak,
      );
    }

    final statusName = raw['status'];
    final savedStatus = statusName is String
        ? TimerStatus.values.firstWhere(
            (element) => element.name == statusName,
            orElse: () => TimerStatus.idle,
          )
        : TimerStatus.idle;

    final endAtMs = raw['endAtMs'];
    final remainingMs = raw['remainingMs'];

    if (savedStatus == TimerStatus.running && endAtMs is int) {
      final restoredEndAt = DateTime.fromMillisecondsSinceEpoch(endAtMs);
      final diff = restoredEndAt.difference(DateTime.now());

      if (diff > Duration.zero) {
        _endAt = restoredEndAt;
        remaining = diff;
        status = TimerStatus.running;
        _startTicker();

        await _syncActiveNotifications(restoredEndAt);
      } else {
        // Фаза успела завершиться, пока приложение было выгружено.
        _completePhase(checkPendingOrShow: false);
      }
    } else if (savedStatus == TimerStatus.paused && remainingMs is int) {
      final restoredRemaining = Duration(milliseconds: remainingMs);
      if (restoredRemaining <= Duration.zero) {
        remaining = phaseDuration;
        status = TimerStatus.idle;
        await notifications.cancelAll();
      } else {
        remaining = restoredRemaining > phaseDuration
            ? phaseDuration
            : restoredRemaining;
        status = TimerStatus.paused;
        await notifications.cancelScheduledAlert();
        await notifications.showOngoingPaused(
          phase: phase,
          formattedRemaining: formattedRemaining,
          appSettings: appSettings,
        );
      }
    } else {
      remaining = phaseDuration;
      status = TimerStatus.idle;
      await notifications.cancelAll();
    }

    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncWithClock();
    }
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

    final endAt = DateTime.now().add(remaining);
    _endAt = endAt;
    status = TimerStatus.running;
    justCompletedPhase = null;

    _startTicker();
    unawaited(_persistState());
    unawaited(_syncActiveNotifications(endAt));

    notifyListeners();
  }

  void pause() {
    if (status != TimerStatus.running) {
      return;
    }

    _updateRemaining();
    _stopTicker();

    status = TimerStatus.paused;

    unawaited(_persistState());
    unawaited(notifications.cancelScheduledAlert());
    unawaited(
      notifications.showOngoingPaused(
        phase: phase,
        formattedRemaining: formattedRemaining,
        appSettings: appSettings,
      ),
    );

    notifyListeners();
  }

  void resetCycle() {
    _stopTicker();

    phase = TimerPhase.work;
    completedWorkSessions = 0;
    remaining = settings.workDuration;
    status = TimerStatus.idle;
    justCompletedPhase = null;

    unawaited(_persistState());
    unawaited(notifications.cancelAll());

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

    unawaited(_persistState());
    unawaited(notifications.cancelAll());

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
          unawaited(_persistState());
          unawaited(
            notifications.showOngoingPaused(
              phase: phase,
              formattedRemaining: formattedRemaining,
              appSettings: appSettings,
            ),
          );
        }
        break;
    }

    notifyListeners();
  }

  void _onAppSettingsChanged() {
    final localeChanged = appSettings.locale != _lastLocale;
    final accentChanged = appSettings.accentColor != _lastAccent;

    _lastLocale = appSettings.locale;
    _lastAccent = appSettings.accentColor;

    if (localeChanged) {
      unawaited(notifications.updateChannelsLocalization(appSettings));
    }

    if (!localeChanged && !accentChanged) {
      return;
    }

    final endAt = _endAt;
    if (status == TimerStatus.running && endAt != null) {
      unawaited(_syncActiveNotifications(endAt));
    } else if (status == TimerStatus.paused) {
      unawaited(
        notifications.showOngoingPaused(
          phase: phase,
          formattedRemaining: formattedRemaining,
          appSettings: appSettings,
        ),
      );
    }
  }

  Future<void> _syncActiveNotifications(DateTime endAt) async {
    final nextPhase = _previewNextPhase();

    await notifications.showOngoingRunning(
      phase: phase,
      nextPhase: nextPhase,
      endAt: endAt,
      appSettings: appSettings,
    );

    await notifications.schedulePhaseFinished(
      completedPhase: phase,
      nextPhase: nextPhase,
      endAt: endAt,
      appSettings: appSettings,
    );
  }

  void _syncWithClock() {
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
    _syncWithClock();
  }

  void _updateRemaining() {
    final endAt = _endAt;

    if (endAt == null) {
      return;
    }

    final difference = endAt.difference(DateTime.now());

    remaining = difference.isNegative ? Duration.zero : difference;
  }

  void _completePhase({bool checkPendingOrShow = true}) {
    final completedPhase = phase;

    _stopTicker();

    if (completedPhase == TimerPhase.work) {
      completedWorkSessions = math.min(
        completedWorkSessions + 1,
        settings.sessionsBeforeLongBreak,
      );
    }

    justCompletedPhase = completedPhase;

    final nextPhase = _nextPhaseAfter(completedPhase);
    phase = nextPhase;

    if (completedPhase == TimerPhase.longBreak) {
      completedWorkSessions = 0;
    }

    remaining = phaseDuration;
    status = TimerStatus.idle;

    unawaited(_persistState());
    unawaited(notifications.cancelOngoing());

    if (checkPendingOrShow) {
      unawaited(
        notifications.showPhaseFinishedIfNotDelivered(
          completedPhase: completedPhase,
          nextPhase: nextPhase,
          appSettings: appSettings,
        ),
      );
    } else {
      unawaited(notifications.cancelScheduledAlert());
    }

    notifyListeners();
  }

  TimerPhase _previewNextPhase() {
    if (phase == TimerPhase.work) {
      final nextCompleted = math.min(
        completedWorkSessions + 1,
        settings.sessionsBeforeLongBreak,
      );

      return nextCompleted >= settings.sessionsBeforeLongBreak
          ? TimerPhase.longBreak
          : TimerPhase.shortBreak;
    }

    return TimerPhase.work;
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

  Future<void> _persistState() {
    return SettingsStore.update((data) {
      data[_stateKey] = <String, dynamic>{
        'phase': phase.name,
        'status': status.name,
        'completedWorkSessions': completedWorkSessions,
        'remainingMs': remaining.inMilliseconds,
        'endAtMs': _endAt?.millisecondsSinceEpoch,
      };

      return data;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    settings.removeListener(_onSettingsChanged);
    appSettings.removeListener(_onAppSettingsChanged);
    _ticker?.cancel();
    super.dispose();
  }
}
