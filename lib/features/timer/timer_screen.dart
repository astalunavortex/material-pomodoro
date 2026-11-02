import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:material_pomodoro/l10n/generated/app_localizations.dart';

import 'timer_controller.dart';
import 'timer_phase.dart';

Color _alpha(Color color, double opacity) {
  return color.withAlpha((opacity * 255).clamp(0, 255).round());
}

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PomodoroTimerController>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FittedBox(
              fit: BoxFit.contain,
              alignment: Alignment.center,
              child: _TimerContent(controller: controller, l10n: l10n),
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> _confirmReset({
    required BuildContext context,
    required PomodoroTimerController controller,
    required AppLocalizations l10n,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.resetCycleTitle),
          content: Text(l10n.resetCycleMessage),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(l10n.reset),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      controller.resetCycle();
    }
  }

  static Future<void> _confirmSkip({
    required BuildContext context,
    required PomodoroTimerController controller,
    required AppLocalizations l10n,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.skipPhaseTitle),
          content: Text(l10n.skipPhaseMessage),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(l10n.skip),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      controller.skipPhase();
    }
  }
}

class _TimerContent extends StatelessWidget {
  final PomodoroTimerController controller;
  final AppLocalizations l10n;

  const _TimerContent({required this.controller, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final accent = colorScheme.primary;
    final neutralIconColor = _alpha(colorScheme.onSurface, 0.8);
    final phaseTextColor = _alpha(colorScheme.onSurface, 0.85);
    final trackColor = colorScheme.surfaceContainerHighest;

    return SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 320,
            height: 320,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: controller.progress,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: trackColor,
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _phaseIcon(controller.phase),
                        size: 36,
                        color: neutralIconColor,
                      ),

                      const SizedBox(height: 12),

                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          controller.formattedRemaining,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 64,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                            fontFeatures: const [
                              ui.FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        _phaseName(controller.phase, l10n),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: phaseTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _SessionDots(controller: controller),

          const SizedBox(height: 24),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CircleIconButton(
                icon: Icons.replay,
                onPressed: () {
                  TimerScreen._confirmReset(
                    context: context,
                    controller: controller,
                    l10n: l10n,
                  );
                },
              ),

              const SizedBox(width: 16),

              _CircleIconButton(
                icon: controller.status == TimerStatus.running
                    ? Icons.pause
                    : Icons.play_arrow,
                onPressed: controller.toggleStartPause,
              ),

              const SizedBox(width: 16),

              _CircleIconButton(
                icon: Icons.skip_next,
                onPressed: () {
                  TimerScreen._confirmSkip(
                    context: context,
                    controller: controller,
                    l10n: l10n,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _phaseIcon(TimerPhase phase) {
    switch (phase) {
      case TimerPhase.work:
        return Icons.work;
      case TimerPhase.shortBreak:
        return Icons.coffee;
      case TimerPhase.longBreak:
        return Icons.spa;
    }
  }

  String _phaseName(TimerPhase phase, AppLocalizations l10n) {
    switch (phase) {
      case TimerPhase.work:
        return l10n.work;
      case TimerPhase.shortBreak:
        return l10n.shortBreak;
      case TimerPhase.longBreak:
        return l10n.longBreak;
    }
  }
}

class _SessionDots extends StatelessWidget {
  final PomodoroTimerController controller;

  const _SessionDots({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final accent = colorScheme.primary;
    final inactiveBorder = colorScheme.outlineVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(controller.settings.sessionsBeforeLongBreak, (
        index,
      ) {
        final isCompleted = index < controller.completedWorkSessions;

        final isCurrent =
            controller.phase == TimerPhase.work &&
            index == controller.completedWorkSessions;

        return Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? accent : Colors.transparent,
            border: Border.all(
              color: isCompleted || isCurrent ? accent : inactiveBorder,
              width: 2,
            ),
          ),
        );
      }),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _CircleIconButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: 56,
      height: 56,
      child: IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: colorScheme.surfaceContainerHighest,
          foregroundColor: colorScheme.primary,
          minimumSize: const Size(56, 56),
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
        ),
        icon: Icon(icon, size: 28),
      ),
    );
  }
}
