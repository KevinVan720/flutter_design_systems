/// Whether a popover is open, for what is in its anchor. Inside ui_core; not
/// exported.
library;

import 'package:flutter/widgets.dart';

/// Tells what is in the anchor of a `RawPopover` whether its surface is open:
/// a tooltip on a menu's key stays down over the menu.
class AnchorOpen extends InheritedWidget {
  /// [child], the anchor, hears [open].
  const AnchorOpen({super.key, required this.open, required super.child});

  /// Whether the surface is open.
  final bool open;

  /// Whether [context] is in the anchor of a popover that is open; it builds
  /// again when that changes.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AnchorOpen>()?.open ?? false;

  @override
  bool updateShouldNotify(AnchorOpen oldWidget) => open != oldWidget.open;
}
