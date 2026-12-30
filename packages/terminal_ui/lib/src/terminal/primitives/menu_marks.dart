/// Which row of an open menu is highlighted.
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Highlights one row of an open menu: the one with the focus.
///
/// A mouse that moves over a row gives it the focus. In a menu opened with the
/// mouse or a finger no row is highlighted until the mouse moves or a key is
/// pressed.
class TermMenuMarks extends StatefulWidget {
  /// Highlights the rows in [child].
  const TermMenuMarks({super.key, this.quietFirst = true, required this.child});

  /// Whether the first key only shows the highlighted row; set it to false
  /// where an option is chosen already.
  final bool quietFirst;

  /// The rows.
  final Widget child;

  /// Puts [child] into a menu without its highlight.
  static Widget none({required Widget child}) =>
      _Marks(shown: null, pointerLed: null, state: null, child: child);

  /// Begins to notice whether a key or a press came last. Call it where the
  /// menu's button is built.
  static void watchInput() => _LastInput.watch();

  /// Whether the menu at [context] shows its highlighted row; null outside a
  /// menu.
  static bool? shownOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Marks>()?.shown;

  /// Whether the mouse chose the highlighted row of the menu at [context]; null
  /// outside a menu.
  static bool? pointerLedOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Marks>()?.pointerLed;

  /// Shows the highlighted row of the menu at [context], as a key does.
  static void show(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_Marks>()?.state?._show();

  /// Shows the highlighted row of the menu at [context], as a mouse does.
  static void point(BuildContext context) => context
      .getInheritedWidgetOfExactType<_Marks>()
      ?.state
      ?._show(pointer: true);

  @override
  State<TermMenuMarks> createState() => _TermMenuMarksState();
}

class _TermMenuMarksState extends State<TermMenuMarks> {
  late bool _shown = !_LastInput.pointerLast;
  bool _pointerLed = false;

  @override
  void initState() {
    super.initState();
    _LastInput.keys.add(_anyKey);
  }

  @override
  void dispose() {
    _LastInput.keys.remove(_anyKey);
    super.dispose();
  }

  void _show({bool pointer = false}) {
    if (!mounted || (_shown && _pointerLed == pointer)) return;
    setState(() {
      _shown = true;
      _pointerLed = pointer;
    });
  }

  // A key a row under it takes itself (a calendar's arrows), which never
  // reaches [_key]: shown once the key has done its work.
  void _anyKey() => scheduleMicrotask(_show);

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (_shown || event is! KeyDownEvent) return KeyEventResult.ignored;
    _show();
    if (!widget.quietFirst) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: _key,
    child: _Marks(
      shown: _shown,
      pointerLed: _pointerLed,
      state: this,
      child: widget.child,
    ),
  );
}

class _Marks extends InheritedWidget {
  const _Marks({
    required this.shown,
    required this.pointerLed,
    required this.state,
    required super.child,
  });

  final bool? shown;
  final bool? pointerLed;
  final _TermMenuMarksState? state;

  @override
  bool updateShouldNotify(_Marks old) =>
      shown != old.shown || pointerLed != old.pointerLed;
}

/// Whether a press came after the last key.
abstract final class _LastInput {
  static bool _routed = false;
  static bool pointerLast = false;

  /// Called on every key.
  static final keys = <VoidCallback>{};

  static void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) pointerLast = true;
  }

  static bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) {
      pointerLast = false;
      for (final heard in keys.toList()) {
        heard();
      }
    }
    return false;
  }

  static void watch() {
    if (!_routed) {
      _routed = true;
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    }
    // Taken off and put back, so it is there once whoever cleared the
    // keyboard's handlers (a test between its cases).
    HardwareKeyboard.instance
      ..removeHandler(_onKey)
      ..addHandler(_onKey);
  }
}
