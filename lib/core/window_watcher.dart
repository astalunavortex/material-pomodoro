import 'dart:async';

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import 'window_geometry.dart';

class WindowWatcher extends StatefulWidget {
  final Widget child;
  final WindowGeometry geometry;

  const WindowWatcher({super.key, required this.child, required this.geometry});

  @override
  State<WindowWatcher> createState() => _WindowWatcherState();
}

class _WindowWatcherState extends State<WindowWatcher>
    with WindowListener, WidgetsBindingObserver {
  static const Duration _saveDelay = Duration(milliseconds: 350);

  Timer? _saveTimer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    windowManager.removeListener(this);

    _saveTimer?.cancel();

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_closing) {
      return;
    }

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _saveTimer?.cancel();
      unawaited(_saveBounds());
    }
  }

  @override
  void onWindowResize() {
    _scheduleSave();
  }

  @override
  void onWindowClose() {
    if (_closing) {
      return;
    }

    _closing = true;

    _saveTimer?.cancel();

    unawaited(_close());
  }

  Future<void> _close() async {
    await _saveBounds();

    try {
      await windowManager.destroy();
    } catch (e) {
      debugPrint('Failed to destroy window: $e');

      _closing = false;
    }
  }

  void _scheduleSave() {
    _saveTimer?.cancel();

    _saveTimer = Timer(_saveDelay, () => unawaited(_saveBounds()));
  }

  Future<void> _saveBounds() async {
    try {
      final isMaximized = await windowManager.isMaximized();
      final isFullScreen = await windowManager.isFullScreen();

      if (isMaximized || isFullScreen) {
        return;
      }

      final rect = await windowManager.getBounds();

      if (rect.width <= 0 || rect.height <= 0) {
        return;
      }

      await widget.geometry.applyRect(rect);
    } catch (e) {
      debugPrint('Failed to save window bounds: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
