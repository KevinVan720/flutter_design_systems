/// Jumps to the next option that begins with the letter the user types.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The options of an open list, with their [labels] and focus [nodes].
class ApplianceTypeAhead extends StatelessWidget {
  /// An open list whose options can be found by a letter.
  const ApplianceTypeAhead({
    super.key,
    required this.labels,
    required this.nodes,
    required this.child,
  }) : assert(labels.length == nodes.length);

  /// The labels, from the top.
  final List<String> labels;

  /// The focus nodes, from the top; null for a disabled option.
  final List<FocusNode?> nodes;

  /// The list.
  final Widget child;

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isMetaPressed || keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final char = event.character;
    // Space chooses the row, as Enter does: never a jump.
    if (char == null || char.length != 1 || char.trim().isEmpty) {
      return KeyEventResult.ignored;
    }
    final letter = char.toLowerCase();
    final at = nodes.indexWhere((n) => n?.hasPrimaryFocus ?? false);
    for (var step = 1; step <= labels.length; step++) {
      final i = (at + step) % labels.length;
      final node = nodes[i];
      if (node != null &&
          node.canRequestFocus &&
          labels[i].toLowerCase().startsWith(letter)) {
        // Focused and scrolled into the list's view, as the arrows do.
        FocusTraversalPolicy.defaultTraversalRequestFocusCallback(node);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: _key,
    child: child,
  );
}
