/// A key held from before something opened. Inside ui_core; not exported.
library;

import 'package:flutter/services.dart';

/// Tells a key that presses what has the focus from one that was down before
/// that was there: Enter opens a menu, and held a moment longer it would press
/// the menu's first item, again and again.
class RawHeldKey {
  static final Set<LogicalKeyboardKey> _presses = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.gameButtonA,
  };

  final Set<LogicalKeyboardKey> _down = {};

  /// Nothing is down here yet: it opens.
  void reset() => _down.clear();

  /// Whether [event] repeats a press that went down elsewhere. Give it every
  /// event.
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
