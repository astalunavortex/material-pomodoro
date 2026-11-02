import 'package:flutter/foundation.dart';

import 'settings_store.dart';

class TimerSettings extends ChangeNotifier {
  static const int minMinutes = 1;
  static const int maxMinutes = 90;
  static const int minSessions = 1;
  static const int maxSessions = 9;

  static const int _defaultWorkMinutes = 25;
  static const int _defaultShortBreakMinutes = 5;
  static const int _defaultLongBreakMinutes = 15;
  static const int _defaultSessionsBeforeLongBreak = 4;

  int _workMinutes = _defaultWorkMinutes;
  int _shortBreakMinutes = _defaultShortBreakMinutes;
  int _longBreakMinutes = _defaultLongBreakMinutes;
  int _sessionsBeforeLongBreak = _defaultSessionsBeforeLongBreak;

  int get workMinutes => _workMinutes;
  int get shortBreakMinutes => _shortBreakMinutes;
  int get longBreakMinutes => _longBreakMinutes;
  int get sessionsBeforeLongBreak => _sessionsBeforeLongBreak;

  Duration get workDuration => Duration(minutes: _workMinutes);
  Duration get shortBreakDuration => Duration(minutes: _shortBreakMinutes);
  Duration get longBreakDuration => Duration(minutes: _longBreakMinutes);

  Future<void> initialize() async {
    await _load();
    notifyListeners();
  }

  Future<void> setWorkMinutes(int value) async {
    final next = _clampMinutes(value);
    if (_workMinutes == next) return;
    _workMinutes = next;
    notifyListeners();
    await _save();
  }

  Future<void> setShortBreakMinutes(int value) async {
    final next = _clampMinutes(value);
    if (_shortBreakMinutes == next) return;
    _shortBreakMinutes = next;
    notifyListeners();
    await _save();
  }

  Future<void> setLongBreakMinutes(int value) async {
    final next = _clampMinutes(value);
    if (_longBreakMinutes == next) return;
    _longBreakMinutes = next;
    notifyListeners();
    await _save();
  }

  Future<void> setSessionsBeforeLongBreak(int value) async {
    final next = _clampSessions(value);
    if (_sessionsBeforeLongBreak == next) return;
    _sessionsBeforeLongBreak = next;
    notifyListeners();
    await _save();
  }

  Future<void> resetToDefaults() async {
    final changed =
        _workMinutes != _defaultWorkMinutes ||
        _shortBreakMinutes != _defaultShortBreakMinutes ||
        _longBreakMinutes != _defaultLongBreakMinutes ||
        _sessionsBeforeLongBreak != _defaultSessionsBeforeLongBreak;

    if (!changed) return;

    _workMinutes = _defaultWorkMinutes;
    _shortBreakMinutes = _defaultShortBreakMinutes;
    _longBreakMinutes = _defaultLongBreakMinutes;
    _sessionsBeforeLongBreak = _defaultSessionsBeforeLongBreak;

    notifyListeners();
    await _save();
  }

  int _clampMinutes(int value) => value.clamp(minMinutes, maxMinutes);
  int _clampSessions(int value) => value.clamp(minSessions, maxSessions);

  Future<void> _load() async {
    final data = await SettingsStore.read();
    final timer = data['timer'];

    if (timer is Map) {
      final map = timer.cast<String, dynamic>();

      _workMinutes = _readInt(map['workMinutes'], _workMinutes, _clampMinutes);
      _shortBreakMinutes = _readInt(
        map['shortBreakMinutes'],
        _shortBreakMinutes,
        _clampMinutes,
      );
      _longBreakMinutes = _readInt(
        map['longBreakMinutes'],
        _longBreakMinutes,
        _clampMinutes,
      );
      _sessionsBeforeLongBreak = _readInt(
        map['sessionsBeforeLongBreak'],
        _sessionsBeforeLongBreak,
        _clampSessions,
      );
    }
  }

  int _readInt(Object? value, int fallback, int Function(int) clamp) {
    if (value is! num) return fallback;
    return clamp(value.toInt());
  }

  Future<void> _save() {
    return SettingsStore.update((data) {
      data['timer'] = {
        'workMinutes': _workMinutes,
        'shortBreakMinutes': _shortBreakMinutes,
        'longBreakMinutes': _longBreakMinutes,
        'sessionsBeforeLongBreak': _sessionsBeforeLongBreak,
      };
      return data;
    });
  }
}
