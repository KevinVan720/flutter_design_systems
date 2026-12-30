/// Focus nodes for items of which Tab reaches only one. Not exported.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The focus nodes of a row of items, of which Tab reaches one.
class RovingFocus {
  /// Focus nodes with the name [debugLabel] and a number.
  RovingFocus(this.debugLabel);

  /// The debug label of the nodes.
  final String debugLabel;

  final List<FocusNode> _nodes = [];

  /// The node of item [index].
  FocusNode operator [](int index) => _nodes[index];

  /// Keeps [count] nodes, one for each item.
  void sync(int count) {
    while (_nodes.length < count) {
      _nodes.add(FocusNode(debugLabel: '$debugLabel ${_nodes.length}'));
    }
    while (_nodes.length > count) {
      _nodes.removeLast().dispose();
    }
  }

  /// Lets Tab reach only item [stop]; null for none.
  void stopAt(int? stop) {
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i != stop;
    }
  }

  /// Makes the widgets of the nodes check again whether those can take the
  /// focus. They don't notice it when an [ExcludeFocus] round them changes.
  void askAgain() {
    for (final node in _nodes) {
      // A property that changes tells the node's listeners; back again, it is
      // as it was.
      node
        ..skipTraversal = !node.skipTraversal
        ..skipTraversal = !node.skipTraversal;
    }
  }

  /// The item that [event] moves to from item [from], or null for any other
  /// key. It goes round at the ends and passes over items that aren't
  /// [enabled].
  static int? target(
    KeyEvent event, {
    required int from,
    required int count,
    required Axis axis,
    required TextDirection textDirection,
    required bool Function(int index) enabled,
  }) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return null;
    final rtl = textDirection == TextDirection.rtl;
    final horizontal = axis == Axis.horizontal;
    final forward = horizontal
        ? (rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight)
        : LogicalKeyboardKey.arrowDown;
    final back = horizontal
        ? (rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft)
        : LogicalKeyboardKey.arrowUp;
    // The first enabled item [step] at a time from [start], wrapping.
    int step(int start, int step) {
      for (var k = 1; k <= count; k++) {
        final i = (start + step * k) % count;
        if (enabled(i)) return i;
      }
      return from;
    }

    final key = event.logicalKey;
    if (key == forward) return step(from, 1);
    if (key == back) return step(from, -1);
    if (key == LogicalKeyboardKey.home) return step(-1, 1);
    if (key == LogicalKeyboardKey.end) return step(0, -1);
    return null;
  }

  /// Disposes the nodes.
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    _nodes.clear();
  }
}
