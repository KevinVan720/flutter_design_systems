/// What of a widget is meant while the widget itself has the focus.
library;

import 'package:flutter/widgets.dart';

/// Says that [node] has the focus for a [part] of its widget: a calendar has it
/// for one of its days. What opens round it brings that part into view, not the
/// whole. It stands right above the widget [node] belongs to.
class FocusHeldFor extends InheritedWidget {
  /// [node] below has the focus for [part].
  const FocusHeldFor({
    super.key,
    required this.node,
    required this.part,
    required super.child,
  });

  /// The node that has the focus.
  final FocusNode node;

  /// The part, as it is drawn now; null: none.
  final RenderObject? Function() part;

  /// The part [node] has the focus for; null: its whole widget.
  static RenderObject? of(FocusNode node) {
    final held = node.context?.getInheritedWidgetOfExactType<FocusHeldFor>();
    return held?.node == node ? held!.part() : null;
  }

  @override
  bool updateShouldNotify(FocusHeldFor oldWidget) => false;
}
