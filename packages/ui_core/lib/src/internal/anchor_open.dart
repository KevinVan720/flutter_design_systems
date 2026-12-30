/// Tells the anchor of a popover whether the popover is open. Inside ui_core;
/// not exported.
library;

import 'package:flutter/widgets.dart';

/// Tells what is in the anchor of a `RawPopover` whether the popover is open,
/// so that a tooltip there stays hidden.
class AnchorOpen extends InheritedWidget {
  /// Tells [child] whether the popover is [open].
  const AnchorOpen({super.key, required this.open, required super.child});

  /// Whether the popover is open.
  final bool open;

  /// Whether [context] is in the anchor of an open popover. It rebuilds when
  /// that changes.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AnchorOpen>()?.open ?? false;

  @override
  bool updateShouldNotify(AnchorOpen oldWidget) => open != oldWidget.open;
}
