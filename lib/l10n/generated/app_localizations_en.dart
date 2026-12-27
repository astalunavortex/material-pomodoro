// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Material Pomodoro';

  @override
  String get timer => 'Timer';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get duration => 'Duration';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get accentColor => 'Accent color';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentRed => 'Red';

  @override
  String get language => 'Language';

  @override
  String get interfaceLanguage => 'Interface language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageRussian => 'Русский';

  @override
  String get work => 'Work';

  @override
  String get shortBreak => 'Short Break';

  @override
  String get longBreak => 'Long Break';

  @override
  String get phaseFinished => 'Phase finished';

  @override
  String get resetCycleTitle => 'Reset cycle?';

  @override
  String get resetCycleMessage => 'The current Pomodoro cycle will be reset.';

  @override
  String get skipPhaseTitle => 'Skip phase?';

  @override
  String get skipPhaseMessage => 'The timer will move to the next phase.';

  @override
  String get cancel => 'Cancel';

  @override
  String get reset => 'Reset';

  @override
  String get skip => 'Skip';

  @override
  String get workDuration => 'Work duration';

  @override
  String get shortBreakDuration => 'Short break duration';

  @override
  String get longBreakDuration => 'Long break duration';

  @override
  String get sessionsBeforeLongBreak => 'Sessions before long break';

  @override
  String get minutesShort => 'min';

  @override
  String get timerRunningWarning => 'Pause the timer to change these settings.';

  @override
  String get resetToDefaults => 'Reset to defaults';

  @override
  String get resetToDefaultsTitle => 'Reset timer settings?';

  @override
  String get resetToDefaultsMessage =>
      'All durations and the session count will be restored to their default values.';

  @override
  String get notificationChannelOngoingName => 'Active timer';

  @override
  String get notificationChannelOngoingDesc =>
      'Shows the remaining time while the Pomodoro timer is running.';

  @override
  String get notificationChannelAlertsName => 'Timer alerts';

  @override
  String get notificationChannelAlertsDesc =>
      'Notifies when a focus session or break finishes.';

  @override
  String get notificationDefaultAction => 'Open timer';

  @override
  String get notificationPaused => 'Paused';

  @override
  String get notificationWorkFinishedBody => 'Time for a short break.';

  @override
  String get notificationWorkFinishedLongBreakBody => 'Time for a long break.';

  @override
  String get notificationBreakFinishedBody => 'Time to get back to work.';

  @override
  String get notificationRunningShortBreakNext => 'Next: Short break';

  @override
  String get notificationRunningLongBreakNext => 'Next: Long break';

  @override
  String get notificationRunningWorkNext => 'Next: Work';
}
