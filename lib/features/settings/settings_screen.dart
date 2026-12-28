import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:material_pomodoro/l10n/generated/app_localizations.dart';

import '../../core/app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _fitLabel(Widget child) {
    return FittedBox(fit: BoxFit.scaleDown, child: child);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context);

    final itemTextStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(title: Text(l10n.theme, style: itemTextStyle)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SegmentedButton<ThemePreference>(
                      showSelectedIcon: false,
                      selected: {settings.themePreference},
                      onSelectionChanged: (selection) {
                        settings.setThemePreference(selection.first);
                      },
                      segments: [
                        ButtonSegment(
                          value: ThemePreference.system,
                          label: _fitLabel(Text(l10n.themeSystem, maxLines: 1)),
                          icon: const Icon(Icons.brightness_auto),
                        ),
                        ButtonSegment(
                          value: ThemePreference.light,
                          label: _fitLabel(Text(l10n.themeLight, maxLines: 1)),
                          icon: const Icon(Icons.light_mode),
                        ),
                        ButtonSegment(
                          value: ThemePreference.dark,
                          label: _fitLabel(Text(l10n.themeDark, maxLines: 1)),
                          icon: const Icon(Icons.dark_mode),
                        ),
                      ],
                    ),
                  ),
                ),

                ListTile(title: Text(l10n.accentColor, style: itemTextStyle)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SegmentedButton<AccentChoice>(
                      showSelectedIcon: false,
                      selected: {settings.accentChoice},
                      onSelectionChanged: (selection) {
                        settings.setAccentChoice(selection.first);
                      },
                      segments: [
                        ButtonSegment(
                          value: AccentChoice.blue,
                          label: _fitLabel(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: AccentChoice.blue.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(l10n.accentBlue),
                              ],
                            ),
                          ),
                        ),
                        ButtonSegment(
                          value: AccentChoice.green,
                          label: _fitLabel(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: AccentChoice.green.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(l10n.accentGreen),
                              ],
                            ),
                        ),
                        ),
                        ButtonSegment(
                          value: AccentChoice.red,
                          label: _fitLabel(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: AccentChoice.red.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(l10n.accentRed),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                ListTile(
                  title: Text(l10n.interfaceLanguage, style: itemTextStyle),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SegmentedButton<LanguagePreference>(
                      showSelectedIcon: false,
                      selected: {settings.languagePreference},
                      onSelectionChanged: (selection) {
                        settings.setLanguagePreference(selection.first);
                      },
                      segments: [
                        ButtonSegment(
                          value: LanguagePreference.system,
                          label: _fitLabel(Text(l10n.languageSystem, maxLines: 1)),
                          icon: const Icon(Icons.settings_suggest),
                        ),
                        ButtonSegment(
                          value: LanguagePreference.english,
                          label: _fitLabel(Text(l10n.languageEnglish, maxLines: 1)),
                          icon: const Icon(Icons.language),
                        ),
                        ButtonSegment(
                          value: LanguagePreference.russian,
                          label: _fitLabel(Text(l10n.languageRussian, maxLines: 1)),
                          icon: const Icon(Icons.translate),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [child, const SizedBox(height: 8)],
      ),
    );
  }
}
