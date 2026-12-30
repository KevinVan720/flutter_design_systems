/// Whether a key or a pointer was used last.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Whether a key was used last, and not a pointer. Only then does an open list
/// show which option the arrow keys are on.
abstract final class ClayKeysShown {
  static bool _shown = true;
  static FocusManager? _manager;
  static bool _routed = false;

  /// True after a key and false after a press with a pointer; true at first.
  static bool get shown {
    _watch();
    return _shown;
  }

  /// [states] for an option in a list, without [WidgetState.focused] while a
  /// pointer was used last.
  static Set<WidgetState> option(Set<WidgetState> states) =>
      shown || !states.contains(WidgetState.focused)
      ? states
      : ({...states}..remove(WidgetState.focused));

  /// Begins to listen for keys and presses. A field with a list calls it when
  /// it is built.
  static void watch() => _watch();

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

  static void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) _shown = false;
  }

  static bool _key(KeyEvent event) {
    if (event is KeyDownEvent) _shown = true;
    return false;
  }
}
