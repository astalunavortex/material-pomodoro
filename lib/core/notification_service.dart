import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:window_manager/window_manager.dart';

import 'package:material_pomodoro/l10n/generated/app_localizations.dart';

import '../features/timer/timer_phase.dart';
import 'app_settings.dart';
import 'settings_store.dart';

class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _ongoingId = 1001;
  static const int _alertId = 1002;

  static const String _ongoingChannelId = 'pomodoro_ongoing';
  static const String _alertChannelId = 'pomodoro_alerts';
  static const String _permissionRequestedKey = 'notifications_permission_requested';

  bool _initialized = false;
  Future<void> _queue = Future.value();

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;
  bool get _isLinux => !kIsWeb && Platform.isLinux;
  bool get _isSupported => _isAndroid || _isLinux;

  Future<void> initialize({required AppSettings appSettings}) async {
    if (!_isSupported || _initialized) {
      return;
    }

    tz.initializeTimeZones();

    final l10n = _resolveL10n(appSettings);

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    final linuxSettings = LinuxInitializationSettings(
      defaultActionName: l10n.notificationDefaultAction,
    );

    final settings = InitializationSettings(
      android: androidSettings,
      linux: linuxSettings,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    if (_isAndroid) {
      await _createOrUpdateChannels(l10n);
    }

    _initialized = true;
  }

  Future<void> requestPermissionOnFirstLaunch() async {
    if (!_isAndroid || !_initialized) {
      return;
    }

    final data = await SettingsStore.read();
    if (data[_permissionRequestedKey] == true) {
      return;
    }

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.requestNotificationsPermission();

    await SettingsStore.update((stored) {
      stored[_permissionRequestedKey] = true;
      return stored;
    });
  }

  Future<void> updateChannelsLocalization(AppSettings appSettings) async {
    if (!_isAndroid || !_initialized) {
      return;
    }

    final l10n = _resolveL10n(appSettings);
    await _createOrUpdateChannels(l10n);
  }

  Future<void> showOngoingRunning({
    required TimerPhase phase,
    required TimerPhase nextPhase,
    required DateTime endAt,
    required AppSettings appSettings,
  }) {
    return _runQueued(() async {
      if (!_isAndroid || !_initialized) {
        return;
      }

      final remaining = endAt.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        await _plugin.cancel(id: _ongoingId);
        return;
      }

      final l10n = _resolveL10n(appSettings);
      final body = switch (nextPhase) {
        TimerPhase.work => l10n.notificationRunningWorkNext,
        TimerPhase.shortBreak => l10n.notificationRunningShortBreakNext,
        TimerPhase.longBreak => l10n.notificationRunningLongBreakNext,
      };

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _ongoingChannelId,
          l10n.notificationChannelOngoingName,
          channelDescription: l10n.notificationChannelOngoingDesc,
          importance: Importance.low,
          priority: Priority.low,
          playSound: false,
          enableVibration: false,
          silent: true,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          showWhen: true,
          when: endAt.millisecondsSinceEpoch,
          usesChronometer: true,
          chronometerCountDown: true,
          timeoutAfter: remaining.inMilliseconds,
          color: appSettings.accentColor,
          category: AndroidNotificationCategory.progress,
          visibility: NotificationVisibility.public,
        ),
      );

      await _plugin.show(
        id: _ongoingId,
        title: _phaseTitle(phase, l10n),
        body: body,
        notificationDetails: details,
      );
    });
  }

  Future<void> showOngoingPaused({
    required TimerPhase phase,
    required String formattedRemaining,
    required AppSettings appSettings,
  }) {
    return _runQueued(() async {
      if (!_isAndroid || !_initialized) {
        return;
      }

      final l10n = _resolveL10n(appSettings);

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _ongoingChannelId,
          l10n.notificationChannelOngoingName,
          channelDescription: l10n.notificationChannelOngoingDesc,
          importance: Importance.low,
          priority: Priority.low,
          playSound: false,
          enableVibration: false,
          silent: true,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          showWhen: false,
          color: appSettings.accentColor,
          category: AndroidNotificationCategory.progress,
          visibility: NotificationVisibility.public,
        ),
      );

      await _plugin.show(
        id: _ongoingId,
        title: '${_phaseTitle(phase, l10n)} · ${l10n.notificationPaused}',
        body: formattedRemaining,
        notificationDetails: details,
      );
    });
  }

  Future<void> schedulePhaseFinished({
    required TimerPhase completedPhase,
    required TimerPhase nextPhase,
    required DateTime endAt,
    required AppSettings appSettings,
  }) {
    return _runQueued(() async {
      if (!_isAndroid || !_initialized) {
        return;
      }

      if (!endAt.isAfter(DateTime.now())) {
        return;
      }

      final l10n = _resolveL10n(appSettings);
      final scheduledDate = tz.TZDateTime.fromMillisecondsSinceEpoch(
        tz.UTC,
        endAt.millisecondsSinceEpoch,
      );

      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final canExact =
          await androidPlugin?.canScheduleExactNotifications() ?? false;
      final scheduleMode = canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      final title = '${_phaseTitle(completedPhase, l10n)} — ${l10n.phaseFinished}';
      final body = _finishedBody(completedPhase, nextPhase, l10n);
      final details = _finishedDetails(appSettings, l10n);

      try {
        await _plugin.zonedSchedule(
          id: _alertId,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: scheduleMode,
          payload: 'phase_finished',
        );
      } catch (_) {
        await _plugin.zonedSchedule(
          id: _alertId,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'phase_finished',
        );
      }
    });
  }

  Future<void> showPhaseFinishedIfNotDelivered({
    required TimerPhase completedPhase,
    required TimerPhase nextPhase,
    required AppSettings appSettings,
  }) {
    return _runQueued(() async {
      if (!_isSupported || !_initialized) {
        return;
      }

      if (_isAndroid) {
        final pending = await _plugin.pendingNotificationRequests();
        final stillPending = pending.any((request) => request.id == _alertId);
        if (!stillPending) {
          return;
        }
        await _plugin.cancel(id: _alertId);
      }

      await _showPhaseFinishedRaw(
        completedPhase: completedPhase,
        nextPhase: nextPhase,
        appSettings: appSettings,
      );
    });
  }

  Future<void> cancelOngoing() {
    return _runQueued(() async {
      if (!_isAndroid || !_initialized) {
        return;
      }
      await _plugin.cancel(id: _ongoingId);
    });
  }

  Future<void> cancelScheduledAlert() {
    return _runQueued(() async {
      if (!_isAndroid || !_initialized) {
        return;
      }
      await _plugin.cancel(id: _alertId);
    });
  }

  Future<void> cancelAll() {
    return _runQueued(() async {
      if (!_isSupported || !_initialized) {
        return;
      }
      await _plugin.cancel(id: _ongoingId);
      await _plugin.cancel(id: _alertId);
    });
  }

  Future<void> _showPhaseFinishedRaw({
    required TimerPhase completedPhase,
    required TimerPhase nextPhase,
    required AppSettings appSettings,
  }) async {
    final l10n = _resolveL10n(appSettings);
    await _plugin.show(
      id: _alertId,
      title: '${_phaseTitle(completedPhase, l10n)} - ${l10n.phaseFinished}',
      body: _finishedBody(completedPhase, nextPhase, l10n),
      notificationDetails: _finishedDetails(appSettings, l10n),
      payload: 'phase_finished',
    );
  }

  Future<void> _createOrUpdateChannels(AppLocalizations l10n) async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) {
      return;
    }

    await androidPlugin.createNotificationChannel(
      AndroidNotificationChannel(
        _ongoingChannelId,
        l10n.notificationChannelOngoingName,
        description: l10n.notificationChannelOngoingDesc,
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      ),
    );

    await androidPlugin.createNotificationChannel(
      AndroidNotificationChannel(
        _alertChannelId,
        l10n.notificationChannelAlertsName,
        description: l10n.notificationChannelAlertsDesc,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      ),
    );
  }

  NotificationDetails _finishedDetails(
    AppSettings appSettings,
    AppLocalizations l10n,
  ) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _alertChannelId,
        l10n.notificationChannelAlertsName,
        channelDescription: l10n.notificationChannelAlertsDesc,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        autoCancel: true,
        ongoing: false,
        color: appSettings.accentColor,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
      ),
      linux: const LinuxNotificationDetails(
        urgency: LinuxNotificationUrgency.normal,
      ),
    );
  }

  AppLocalizations _resolveL10n(AppSettings appSettings) {
    final explicit = appSettings.locale;
    if (explicit != null) {
      return lookupAppLocalizations(explicit);
    }

    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final resolved = deviceLocale.languageCode == 'ru'
        ? const Locale('ru')
        : const Locale('en');

    return lookupAppLocalizations(resolved);
  }

  String _phaseTitle(TimerPhase phase, AppLocalizations l10n) {
    return switch (phase) {
      TimerPhase.work => l10n.work,
      TimerPhase.shortBreak => l10n.shortBreak,
      TimerPhase.longBreak => l10n.longBreak,
    };
  }

  String _finishedBody(
    TimerPhase completedPhase,
    TimerPhase nextPhase,
    AppLocalizations l10n,
  ) {
    if (completedPhase == TimerPhase.work) {
      return nextPhase == TimerPhase.longBreak
          ? l10n.notificationWorkFinishedLongBreakBody
          : l10n.notificationWorkFinishedBody;
    }

    return l10n.notificationBreakFinishedBody;
  }

  void _onNotificationResponse(NotificationResponse response) {
    if (_isLinux) {
      unawaited(_focusDesktopWindow());
    }
  }

  Future<void> _focusDesktopWindow() async {
    if (await windowManager.isMinimized()) {
      await windowManager.restore();
    }
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> _runQueued(Future<void> Function() action) {
    final next = _queue.then((_) => action());
    _queue = next.catchError((Object _) {});
    return next;
  }
}
