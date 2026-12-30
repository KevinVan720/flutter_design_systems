/// Decides which row of an open menu is highlighted: the focused one after a
/// key press, the hovered one after a mouse move.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

bool _keysLast = false;
bool _routed = false;

/// Starts watching whether the last input was a key or the mouse. Safe to call
/// more than once.
void fluent2WatchInput() {
  HardwareKeyboard.instance
    ..removeHandler(_key)
    ..addHandler(_key);
  if (_routed) return;
  _routed = true;
  GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
}

/// Whether the last input was a key rather than the mouse.
bool fluent2KeysLed() =>
    _keysLast ||
    HardwareKeyboard.instance.logicalKeysPressed.any(
      (key) => !_modifiers.contains(key),
    );

final _modifiers = {
  ...LogicalKeyboardKey.expandSynonyms({
    LogicalKeyboardKey.shift,
    LogicalKeyboardKey.control,
    LogicalKeyboardKey.alt,
    LogicalKeyboardKey.meta,
  }),
  LogicalKeyboardKey.shift,
  LogicalKeyboardKey.control,
  LogicalKeyboardKey.alt,
  LogicalKeyboardKey.meta,
  LogicalKeyboardKey.fn,
  LogicalKeyboardKey.capsLock,
};

bool _key(KeyEvent event) {
  if (event is KeyDownEvent && !_modifiers.contains(event.logicalKey)) {
    _keysLast = true;
  }
  return false;
}

void _pointer(PointerEvent event) {
  if (event is PointerDownEvent) _keysLast = false;
}

/// Highlights one row at a time in the menu [child].
class Fluent2MenuLead extends StatefulWidget {
  /// Highlights the rows of [child].
  const Fluent2MenuLead({required this.keys, required this.child, super.key});

  /// Whether the menu was opened with a key.
  final bool keys;

  /// The menu's rows.
  final Widget child;

  /// The state of the open menu around [context]; null outside one.
  static Fluent2MenuLeadState? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Lead>()?.state;

  @override
  State<Fluent2MenuLead> createState() => Fluent2MenuLeadState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('keys', keys));
  }
}

/// Which rows of an open menu are highlighted.
class Fluent2MenuLeadState extends State<Fluent2MenuLead> {
  late bool _keys = widget.keys;
  // Whether the pointer has moved over the menu since it opened: a menu
  // that opens under a resting pointer lights nothing.
  bool _moved = false;
  final _rows = FocusNode(
    debugLabel: 'menu rows',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  /// [states] of a row without the focus or the hover that shouldn't show now.
  Set<WidgetState> shown(Set<WidgetState> states) {
    if (_keys) return states.difference(const {WidgetState.hovered});
    if (_moved) return states.difference(const {WidgetState.focused});
    return states.difference(const {WidgetState.hovered, WidgetState.focused});
  }

  /// Tells that the mouse moved over the row with [node], which then takes the
  /// focus.
  void pointed(FocusNode? node) {
    if (_keys || !_moved) {
      setState(() {
        _keys = false;
        _moved = true;
      });
    }
    if (node != null &&
        _rows.hasFocus &&
        node.canRequestFocus &&
        !node.hasPrimaryFocus) {
      node.requestFocus();
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        !_keys &&
        !_modifiers.contains(event.logicalKey)) {
      setState(() => _keys = true);
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _rows,
    includeSemantics: false,
    onKeyEvent: _key,
    child: _Lead(state: this, keys: _keys, moved: _moved, child: widget.child),
  );
}

class _Lead extends InheritedWidget {
  const _Lead({
    required this.state,
    required this.keys,
    required this.moved,
    required super.child,
  });

  final Fluent2MenuLeadState state;
  final bool keys;
  final bool moved;

  @override
  bool updateShouldNotify(_Lead old) => old.keys != keys || old.moved != moved;
}
