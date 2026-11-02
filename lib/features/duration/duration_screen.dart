import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:material_pomodoro/l10n/generated/app_localizations.dart';

import '../../core/timer_settings.dart';
import '../timer/timer_controller.dart';

class DurationScreen extends StatelessWidget {
  const DurationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<TimerSettings>();
    final controller = context.watch<PomodoroTimerController>();

    final isRunning = controller.status == TimerStatus.running;
    final enabled = !isRunning;
    final minutesSuffix = l10n.minutesShort;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.duration)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (isRunning) ...[
            _RunningBanner(text: l10n.timerRunningWarning),
            const SizedBox(height: 16),
          ],
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _IntSliderTile(
                  label: l10n.workDuration,
                  value: settings.workMinutes,
                  min: TimerSettings.minMinutes,
                  max: TimerSettings.maxMinutes,
                  formatValue: (v) => '$v $minutesSuffix',
                  onChangeEnd: settings.setWorkMinutes,
                  enabled: enabled,
                ),
                _IntSliderTile(
                  label: l10n.shortBreakDuration,
                  value: settings.shortBreakMinutes,
                  min: TimerSettings.minMinutes,
                  max: TimerSettings.maxMinutes,
                  formatValue: (v) => '$v $minutesSuffix',
                  onChangeEnd: settings.setShortBreakMinutes,
                  enabled: enabled,
                ),
                _IntSliderTile(
                  label: l10n.longBreakDuration,
                  value: settings.longBreakMinutes,
                  min: TimerSettings.minMinutes,
                  max: TimerSettings.maxMinutes,
                  formatValue: (v) => '$v $minutesSuffix',
                  onChangeEnd: settings.setLongBreakMinutes,
                  enabled: enabled,
                ),
                _IntSliderTile(
                  label: l10n.sessionsBeforeLongBreak,
                  value: settings.sessionsBeforeLongBreak,
                  min: TimerSettings.minSessions,
                  max: TimerSettings.maxSessions,
                  formatValue: (v) => '$v',
                  onChangeEnd: settings.setSessionsBeforeLongBreak,
                  enabled: enabled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: enabled
                ? () => _confirmReset(context, settings, l10n)
                : null,
            icon: const Icon(Icons.restart_alt),
            label: Text(l10n.resetToDefaults),
          ),
        ],
      ),
    );
  }

  static Future<void> _confirmReset(
    BuildContext context,
    TimerSettings settings,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.resetToDefaultsTitle),
          content: Text(l10n.resetToDefaultsMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.reset),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await settings.resetToDefaults();
    }
  }
}

class _RunningBanner extends StatelessWidget {
  final String text;

  const _RunningBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.pause_circle_outline, color: colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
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
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: child,
      ),
    );
  }
}

class _IntSliderTile extends StatefulWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final String Function(int) formatValue;
  final ValueChanged<int> onChangeEnd;
  final bool enabled;

  const _IntSliderTile({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.formatValue,
    required this.onChangeEnd,
    required this.enabled,
  });

  @override
  State<_IntSliderTile> createState() => _IntSliderTileState();
}

class _IntSliderTileState extends State<_IntSliderTile> {
  late int _value = widget.value;

  @override
  void didUpdateWidget(covariant _IntSliderTile oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.value != oldWidget.value) {
      _value = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(widget.label, style: theme.textTheme.titleMedium),
          trailing: Text(
            widget.formatValue(_value),
            style: theme.textTheme.titleMedium?.copyWith(
              color: widget.enabled
                  ? colorScheme.primary
                  : colorScheme.onSurface.withAlpha(120),
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Slider(
            value: _value.toDouble(),
            min: widget.min.toDouble(),
            max: widget.max.toDouble(),
            divisions: widget.max - widget.min,
            label: widget.formatValue(_value),
            onChanged: widget.enabled
                ? (v) => setState(() => _value = v.round())
                : null,
            onChangeEnd: widget.enabled
                ? (v) => widget.onChangeEnd(v.round())
                : null,
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}
