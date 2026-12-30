/// Whether focus rings show: after a key press, but not after a click or a tap.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Whether the last input was a key, which decides whether focus rings show.
abstract final class Fluent2KeysShown {
  static bool _shown = true;
  static FocusManager? _manager;
  static bool _routed = false;

  /// Called when [shown] changes.
  static final _listeners = <VoidCallback>{};

  /// True after a key press and at the start, false after a click or a tap.
  static bool get shown {
    _watch();
    return _shown;
  }

  /// Calls [listener] whenever [shown] changes, until [removeListener].
  static void addListener(VoidCallback listener) {
    _watch();
    _listeners.add(listener);
  }

  /// Stops calling [listener].
  static void removeListener(VoidCallback listener) =>
      _listeners.remove(listener);

  static void _watch() {
    final manager = FocusManager.instance;
    if (identical(manager, _manager)) return;
    // A new focus manager (each test has its own): the input starts again.
    _manager = manager;
    _shown = true;
    if (!_routed) {
      _routed = true;
      GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    }
    HardwareKeyboard.instance
      ..removeHandler(_key)
      ..addHandler(_key);
  }

  static void _set(bool shown) {
    if (shown == _shown) return;
    _shown = shown;
    for (final listener in _listeners.toList()) {
      listener();
    }
  }

  static void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) _set(false);
  }

  static bool _key(KeyEvent event) {
    if (event is KeyDownEvent) _set(true);
    return false;
  }
}
