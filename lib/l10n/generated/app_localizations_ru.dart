// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Material Pomodoro';

  @override
  String get timer => 'Таймер';

  @override
  String get settings => 'Настройки';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get theme => 'Тема';

  @override
  String get duration => 'Длительность';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get accentColor => 'Акцентный цвет';

  @override
  String get accentBlue => 'Синий';

  @override
  String get accentGreen => 'Зелёный';

  @override
  String get accentRed => 'Красный';

  @override
  String get language => 'Язык';

  @override
  String get interfaceLanguage => 'Язык интерфейса';

  @override
  String get languageSystem => 'Системный';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageRussian => 'Русский';

  @override
  String get work => 'Работа';

  @override
  String get shortBreak => 'Короткий перерыв';

  @override
  String get longBreak => 'Длинный перерыв';

  @override
  String get phaseFinished => 'Фаза завершена';

  @override
  String get resetCycleTitle => 'Сбросить цикл?';

  @override
  String get resetCycleMessage => 'Текущий цикл Pomodoro будет сброшен.';

  @override
  String get skipPhaseTitle => 'Пропустить фазу?';

  @override
  String get skipPhaseMessage => 'Таймер перейдёт к следующей фазе.';

  @override
  String get cancel => 'Отмена';

  @override
  String get reset => 'Сбросить';

  @override
  String get skip => 'Пропустить';

  @override
  String get workDuration => 'Длительность работы';

  @override
  String get shortBreakDuration => 'Длительность короткого перерыва';

  @override
  String get longBreakDuration => 'Длительность длинного перерыва';

  @override
  String get sessionsBeforeLongBreak => 'Сессий до длинного перерыва';

  @override
  String get minutesShort => 'мин';

  @override
  String get timerRunningWarning =>
      'Поставьте таймер на паузу, чтобы изменить настройки.';

  @override
  String get resetToDefaults => 'Сбросить к значениям по умолчанию';

  @override
  String get resetToDefaultsTitle => 'Сбросить настройки таймера?';

  @override
  String get resetToDefaultsMessage =>
      'Все длительности и количество сессий будут восстановлены по умолчанию.';

  @override
  String get notificationChannelOngoingName => 'Активный таймер';

  @override
  String get notificationChannelOngoingDesc =>
      'Показывает оставшееся время во время работы таймера Pomodoro.';

  @override
  String get notificationChannelAlertsName => 'Оповещения таймера';

  @override
  String get notificationChannelAlertsDesc =>
      'Уведомляет о завершении рабочей сессии или перерыва.';

  @override
  String get notificationDefaultAction => 'Открыть таймер';

  @override
  String get notificationPaused => 'Пауза';

  @override
  String get notificationWorkFinishedBody => 'Время для короткого перерыва.';

  @override
  String get notificationWorkFinishedLongBreakBody =>
      'Время для длинного перерыва.';

  @override
  String get notificationBreakFinishedBody => 'Время вернуться к работе.';

  @override
  String get notificationRunningShortBreakNext => 'Далее: Короткий перерыв';

  @override
  String get notificationRunningLongBreakNext => 'Далее: Длинный перерыв';

  @override
  String get notificationRunningWorkNext => 'Далее: Работа';
}
