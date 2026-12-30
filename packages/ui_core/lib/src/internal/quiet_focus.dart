/// Marks focus that ui_core gives back, such as when a popover closes, so that
/// a field doesn't open its list again. Inside ui_core; not exported.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

/// Gives the focus back.
abstract final class RawQuietFocus {
  static FocusNode? _node;

  /// Focuses [node] and marks it as given back.
  static void restore(FocusNode node) {
    _node = node;
    node.requestFocus();
    // The focus moves in a microtask the request queued; the note lasts
    // until it has.
    scheduleMicrotask(() {
      if (identical(_node, node)) _node = null;
    });
  }

  /// Whether the focus is being given back.
  static bool get isRestoring {
    final node = _node;
    final primary = FocusManager.instance.primaryFocus;
    return node != null &&
        primary != null &&
        (identical(primary, node) || primary.ancestors.contains(node));
  }
}
