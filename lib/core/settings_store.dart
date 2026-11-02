import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class SettingsStore {
  static const String appName = 'MaterialPomodoro';

  static Future<void> _queue = Future.value();

  static Future<File?> _configFile() async {
    if (Platform.isLinux) {
      final xdgConfigHome = Platform.environment['XDG_CONFIG_HOME'];
      final home = Platform.environment['HOME'];

      String? configRoot;

      if (xdgConfigHome != null && xdgConfigHome.isNotEmpty) {
        configRoot = xdgConfigHome;
      } else if (home != null && home.isNotEmpty) {
        configRoot = p.join(home, '.config');
      }

      if (configRoot == null) {
        debugPrint('Cannot determine Linux config directory');
        return null;
      }

      return File(p.join(configRoot, appName, 'config.json'));
    }

    final directory = await getApplicationSupportDirectory();

    return File(p.join(directory.path, 'config.json'));
  }

  static Future<Map<String, dynamic>> read() async {
    try {
      final file = await _configFile();

      if (file == null) {
        debugPrint('Config file is unavailable');
        return {};
      }

      return await _readFile(file);
    } catch (error) {
      debugPrint('Failed to load settings: $error');
      return {};
    }
  }

  static Future<void> update(
    Map<String, dynamic> Function(Map<String, dynamic> current) mutate,
  ) {
    final task = _queue.then((_) => _update(mutate)).catchError((_) {});

    _queue = task;

    return task;
  }

  static Future<void> _update(
    Map<String, dynamic> Function(Map<String, dynamic> current) mutate,
  ) async {
    try {
      final file = await _configFile();

      if (file == null) {
        debugPrint('Config file is unavailable');
        return;
      }

      final next = mutate(await _readFile(file));

      await file.parent.create(recursive: true);

      const encoder = JsonEncoder.withIndent('  ');
      final text = encoder.convert(next);

      await file.writeAsString(text);
    } catch (error) {
      debugPrint('Failed to save settings: $error');
    }
  }

  static Future<Map<String, dynamic>> _readFile(File file) async {
    if (!await file.exists()) {
      return {};
    }

    try {
      final decoded = jsonDecode(await file.readAsString());

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return decoded.cast<String, dynamic>();
      }

      return {};
    } catch (error) {
      debugPrint('Failed to parse settings: $error');
      return {};
    }
  }
}
