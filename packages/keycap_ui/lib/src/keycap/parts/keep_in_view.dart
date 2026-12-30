/// Keeps the focused row of an open list in view.
library;

import 'package:flutter/widgets.dart';

/// Scrolls the list to the row of each of the [nodes] when it gets the focus.
void keycapKeepInView(List<FocusNode> nodes) {
  for (final node in nodes) {
    node.addListener(() => _show(node));
  }
}

void _show(FocusNode node) {
  final context = node.context;
  if (!node.hasPrimaryFocus || context == null || !context.mounted) return;
  // Just far enough: down to a row below the view, up to one above it.
  Scrollable.ensureVisible(
    context,
    alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
  );
  Scrollable.ensureVisible(
    context,
    alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
  );
}
