/// Says which part of a widget the focus is for.
library;

import 'package:flutter/widgets.dart';

/// Says that [node] is focused for a [part] of its widget, such as a day of a
/// calendar, so that only that is scrolled into view. Put it directly above the
/// widget with [node].
class FocusHeldFor extends InheritedWidget {
  /// Says that [node] is focused for [part].
  const FocusHeldFor({
    super.key,
    required this.node,
    required this.part,
    required super.child,
  });

  /// The node with the focus.
  final FocusNode node;

  /// Returns the render object the focus is for; null for none.
  final RenderObject? Function() part;

  /// What [node] is focused for; null for its whole widget.
  static RenderObject? of(FocusNode node) {
    final held = node.context?.getInheritedWidgetOfExactType<FocusHeldFor>();
    return held?.node == node ? held!.part() : null;
  }

  @override
  bool updateShouldNotify(FocusHeldFor oldWidget) => false;
}
