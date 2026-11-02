import 'dart:math' as math;
import 'dart:ui';

import 'settings_store.dart';

class WindowGeometry {
  static const double minWidth = 600;
  static const double minHeight = 720;

  double _width = minWidth;
  double _height = minHeight;

  double get width => _width;
  double get height => _height;

  Size get size => Size(_width, _height);

  static Future<WindowGeometry> load() async {
    final geometry = WindowGeometry();
    final data = await SettingsStore.read();

    final width = data['windowWidth'];
    if (width is num) {
      geometry._width = math.max(minWidth, width.toDouble());
    }

    final height = data['windowHeight'];
    if (height is num) {
      geometry._height = math.max(minHeight, height.toDouble());
    }

    return geometry;
  }

  Future<void> applyRect(Rect rect) async {
    if (rect.width <= 0 || rect.height <= 0) {
      return;
    }

    final width = math.max(minWidth, rect.width).roundToDouble();
    final height = math.max(minHeight, rect.height).roundToDouble();

    if (_isSameSize(width, height)) {
      return;
    }

    _width = width;
    _height = height;

    await SettingsStore.update((data) {
      data['windowWidth'] = width;
      data['windowHeight'] = height;

      return data;
    });
  }

  bool _isSameSize(double width, double height) {
    return (width - _width).abs() < 0.5 && (height - _height).abs() < 0.5;
  }
}
