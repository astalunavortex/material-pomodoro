import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import 'package:material_pomodoro/l10n/generated/app_localizations.dart';

import 'core/app_settings.dart';
import 'core/app_theme.dart';
import 'core/desktop_check.dart';
import 'core/notification_service.dart';
import 'core/timer_settings.dart';
import 'core/window_geometry.dart';
import 'core/window_watcher.dart';

import 'features/duration/duration_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/timer/timer_controller.dart';
import 'features/timer/timer_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appSettings = AppSettings();
  final timerSettings = TimerSettings();

  await Future.wait([appSettings.initialize(), timerSettings.initialize()]);

  final notifications = NotificationService();
  await notifications.initialize(appSettings: appSettings);

  final timerController = PomodoroTimerController(
    settings: timerSettings,
    appSettings: appSettings,
    notifications: notifications,
  );
  await timerController.initialize();

  final geometry = isDesktop ? await WindowGeometry.load() : WindowGeometry();

  if (isDesktop) {
    await _bootstrapWindow(geometry);
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appSettings),
        ChangeNotifierProvider.value(value: timerSettings),
        ChangeNotifierProvider.value(value: timerController),
        Provider<NotificationService>.value(value: notifications),
        Provider<WindowGeometry>.value(value: geometry),
      ],
      child: const MaterialPomodoroApp(),
    ),
  );
}

Future<void> _bootstrapWindow(WindowGeometry geometry) async {
  await windowManager.ensureInitialized();

  final minSize = Size(WindowGeometry.minWidth, WindowGeometry.minHeight);
  final initialSize = Size(
    math.max(geometry.width, minSize.width),
    math.max(geometry.height, minSize.height),
  );

  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      size: initialSize,
      center: true,
      minimumSize: minSize,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      title: 'Material Pomodoro',
    ),
    () async {
      await windowManager.setMinimumSize(minSize);
      await windowManager.setSize(initialSize);
      await windowManager.center();

      await windowManager.show();
      await windowManager.focus();
    },
  );
}

class MaterialPomodoroApp extends StatelessWidget {
  const MaterialPomodoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return MaterialApp(
      title: 'Material Pomodoro',
      onGenerateTitle: (context) => 'Material Pomodoro',
      debugShowCheckedModeBanner: false,

      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: settings.locale,

      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale == null) {
          return const Locale('en');
        }

        for (final supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == deviceLocale.languageCode) {
            return supportedLocale;
          }
        }

        return const Locale('en');
      },

      theme: AppTheme.build(Brightness.light, settings.accentColor),
      darkTheme: AppTheme.build(Brightness.dark, settings.accentColor),
      themeMode: settings.themeMode,
      themeAnimationDuration: Duration.zero,

      home: isDesktop
          ? WindowWatcher(
              geometry: context.read<WindowGeometry>(),
              child: HomeShell(),
            )
          : const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int currentIndex = 0;

  final List<Widget> screens = const [
    TimerScreen(),
    DurationScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      context.read<NotificationService>().requestPermissionOnFirstLaunch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: IndexedStack(index: currentIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.timer_outlined),
            selectedIcon: const Icon(Icons.timer),
            label: l10n.timer,
            tooltip: '',
          ),
          NavigationDestination(
            icon: const Icon(Icons.access_time_outlined),
            selectedIcon: const Icon(Icons.access_time_filled),
            label: l10n.duration,
            tooltip: '',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.settings,
            tooltip: '',
          ),
        ],
      ),
    );
  }
}
