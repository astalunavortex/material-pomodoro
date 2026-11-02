import 'package:flutter/material.dart';

Color _alpha(Color color, double opacity) {
  return color.withAlpha((opacity * 255).clamp(0, 255).round());
}

class _Palette {
  final Color scaffold;
  final Color surface;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color surfaceDim;
  final Color surfaceBright;
  final Color onSurface;
  final Color outline;
  final Color outlineVariant;

  const _Palette({
    required this.scaffold,
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.surfaceDim,
    required this.surfaceBright,
    required this.onSurface,
    required this.outline,
    required this.outlineVariant,
  });

  factory _Palette.light() {
    return const _Palette(
      scaffold: Color(0xFFF4F4F5),
      surface: Color(0xFFEDEDEF),
      surfaceContainerLowest: Color(0xFFF1F1F2),
      surfaceContainerLow: Color(0xFFEDEDEF),
      surfaceContainer: Color(0xFFE9E9EB),
      surfaceContainerHigh: Color(0xFFE4E4E6),
      surfaceContainerHighest: Color(0xFFDEDEE0),
      surfaceDim: Color(0xFFDDDDDF),
      surfaceBright: Color(0xFFF7F7F8),
      onSurface: Color(0xFF202020),
      outline: Color(0xFFC7C7CC),
      outlineVariant: Color(0xFFE2E2E5),
    );
  }

  factory _Palette.dark() {
    return const _Palette(
      scaffold: Color(0xFF111111),
      surface: Color(0xFF171717),
      surfaceContainerLowest: Color(0xFF141414),
      surfaceContainerLow: Color(0xFF171717),
      surfaceContainer: Color(0xFF1B1B1B),
      surfaceContainerHigh: Color(0xFF202020),
      surfaceContainerHighest: Color(0xFF262626),
      surfaceDim: Color(0xFF0F0F0F),
      surfaceBright: Color(0xFF2A2A2A),
      onSurface: Color(0xFFEDEDED),
      outline: Color(0xFF4A4A4F),
      outlineVariant: Color(0xFF2A2A2D),
    );
  }
}

class AppTheme {
  static ThemeData build(Brightness brightness, Color accent) {
    final isDark = brightness == Brightness.dark;
    final palette = isDark ? _Palette.dark() : _Palette.light();

    final baseScheme = isDark ? ColorScheme.dark() : ColorScheme.light();

    final colorScheme = baseScheme.copyWith(
      brightness: brightness,
      primary: accent,
      onPrimary: Colors.white,
      primaryContainer: _alpha(accent, 0.14),
      onPrimaryContainer: palette.onSurface,
      secondary: accent,
      onSecondary: Colors.white,
      secondaryContainer: _alpha(accent, 0.14),
      onSecondaryContainer: palette.onSurface,
      tertiary: accent,
      onTertiary: Colors.white,
      tertiaryContainer: _alpha(accent, 0.14),
      onTertiaryContainer: palette.onSurface,
      error: isDark ? const Color(0xFFF2B8B5) : const Color(0xFFB3261E),
      onError: isDark ? const Color(0xFF601410) : Colors.white,
      errorContainer: isDark
          ? const Color(0xFF8C1D18)
          : const Color(0xFFF9DEDC),
      onErrorContainer: isDark
          ? const Color(0xFFF9DEDC)
          : const Color(0xFF410E0B),
      surface: palette.surface,
      onSurface: palette.onSurface,
      surfaceContainerLowest: palette.surfaceContainerLowest,
      surfaceContainerLow: palette.surfaceContainerLow,
      surfaceContainer: palette.surfaceContainer,
      surfaceContainerHigh: palette.surfaceContainerHigh,
      surfaceContainerHighest: palette.surfaceContainerHighest,
      surfaceDim: palette.surfaceDim,
      surfaceBright: palette.surfaceBright,
      outline: palette.outline,
      outlineVariant: palette.outlineVariant,
      shadow: Colors.black,
      scrim: _alpha(Colors.black, 0.6),
      inverseSurface: isDark
          ? const Color(0xFFE6E6E6)
          : const Color(0xFF303030),
      onInverseSurface: isDark
          ? const Color(0xFF111111)
          : const Color(0xFFF5F5F5),
      inversePrimary: accent,
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.scaffold,
      canvasColor: palette.surfaceContainerHigh,
      cardColor: palette.surfaceContainer,
      dividerColor: palette.outlineVariant,
      splashFactory: InkRipple.splashFactory,

      appBarTheme: AppBarTheme(
        backgroundColor: palette.scaffold,
        foregroundColor: palette.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: palette.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surfaceContainer,
        elevation: 0,
        indicatorColor: _alpha(accent, 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final selected = states.contains(WidgetState.selected);

          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? accent : _alpha(palette.onSurface, 0.8),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final selected = states.contains(WidgetState.selected);

          return IconThemeData(
            size: 24,
            color: selected ? accent : _alpha(palette.onSurface, 0.75),
          );
        }),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: _alpha(palette.onSurface, 0.75),
        textColor: palette.onSurface,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          final selected = states.contains(WidgetState.selected);

          if (selected) {
            return Colors.white;
          }

          return isDark ? const Color(0xFFBDBDBD) : const Color(0xFF616161);
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          final selected = states.contains(WidgetState.selected);

          if (selected) {
            return accent;
          }

          return isDark ? const Color(0xFF333333) : const Color(0xFFD5D5D9);
        }),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: _alpha(accent, 0.18),
        thumbColor: accent,
        overlayColor: _alpha(accent, 0.12),
        valueIndicatorColor: accent,
        valueIndicatorTextStyle: const TextStyle(color: Colors.white),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          side: BorderSide(color: _alpha(accent, 0.6)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: accent),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: palette.onSurface),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            final selected = states.contains(WidgetState.selected);

            if (selected) {
              return _alpha(accent, 0.16);
            }

            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            final selected = states.contains(WidgetState.selected);

            if (selected) {
              return accent;
            }

            return palette.onSurface;
          }),
          side: WidgetStateProperty.all(
            BorderSide(color: palette.outlineVariant),
          ),
        ),
      ),
    );
  }
}
