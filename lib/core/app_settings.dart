import 'package:flutter/material.dart';

import 'settings_store.dart';

enum ThemePreference { system, light, dark }

enum LanguagePreference { system, english, russian }

enum AccentChoice {
  blue(Color(0xFF4A7DFF)),
  green(Color(0xFF16A22D)),
  red(Color(0xFFDC2626));

  const AccentChoice(this.color);

  final Color color;

  static AccentChoice fromName(String? name) {
    return AccentChoice.values.firstWhere(
      (element) => element.name == name,
      orElse: () => AccentChoice.blue,
    );
  }
}

class AppSettings extends ChangeNotifier {
  ThemePreference _themePreference = ThemePreference.system;
  AccentChoice _accentChoice = AccentChoice.blue;
  LanguagePreference _languagePreference = LanguagePreference.system;

  ThemePreference get themePreference => _themePreference;
  AccentChoice get accentChoice => _accentChoice;
  LanguagePreference get languagePreference => _languagePreference;

  Color get accentColor => _accentChoice.color;

  ThemeMode get themeMode => switch (_themePreference) {
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
    ThemePreference.system => ThemeMode.system,
  };

  Locale? get locale => switch (_languagePreference) {
    LanguagePreference.system => null,
    LanguagePreference.english => const Locale('en'),
    LanguagePreference.russian => const Locale('ru'),
  };

  Future<void> initialize() async {
    await _load();
    notifyListeners();
  }

  Future<void> setThemePreference(ThemePreference value) async {
    if (_themePreference == value) return;

    _themePreference = value;
    notifyListeners();

    await _save();
  }

  Future<void> setAccentChoice(AccentChoice value) async {
    if (_accentChoice == value) return;

    _accentChoice = value;
    notifyListeners();

    await _save();
  }

  Future<void> setLanguagePreference(LanguagePreference value) async {
    if (_languagePreference == value) return;

    _languagePreference = value;
    notifyListeners();

    await _save();
  }

  Future<void> _load() async {
    final data = await SettingsStore.read();

    final theme = data['theme'];
    if (theme is String) {
      _themePreference = ThemePreference.values.firstWhere(
        (element) => element.name == theme,
        orElse: () => ThemePreference.system,
      );
    }

    final accent = data['accent'];
    if (accent is String) {
      _accentChoice = AccentChoice.fromName(accent);
    }

    final language = data['language'];
    if (language is String) {
      _languagePreference = LanguagePreference.values.firstWhere(
        (element) => element.name == language,
        orElse: () => LanguagePreference.system,
      );
    }
  }

  Future<void> _save() {
    return SettingsStore.update((data) {
      data['theme'] = _themePreference.name;
      data['accent'] = _accentChoice.name;
      data['language'] = _languagePreference.name;

      return data;
    });
  }
}
