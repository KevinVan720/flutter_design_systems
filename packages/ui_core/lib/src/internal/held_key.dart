/// Ignores a key that was already down when something opened. Inside ui_core;
/// not exported.
library;

import 'package:flutter/services.dart';

/// Tells whether a key was already down before a widget opened, so that holding
/// Enter to open a menu doesn't also press its first item.
class RawHeldKey {
  static final Set<LogicalKeyboardKey> _presses = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.gameButtonA,
  };

  final Set<LogicalKeyboardKey> _down = {};

  /// Call this when the widget opens.
  void reset() => _down.clear();

  /// Whether [event] is the repeat of a key that was already down. Call it for
  /// every event.
  bool isFromBefore(KeyEvent event) {
    final key = event.logicalKey;
    if (!_presses.contains(key)) return false;
    switch (event) {
      case KeyDownEvent():
        _down.add(key);
      case KeyUpEvent():
        _down.remove(key);
      case KeyRepeatEvent():
        return !_down.contains(key);
    }
    return false;
  }
}
