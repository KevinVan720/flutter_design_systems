/// Marks buttons that never take the focus themselves, such as the days of a
/// calendar. Without it, Tab in a browser could stop at them. Inside ui_core;
/// not exported.
library;

import 'package:flutter/widgets.dart';

/// Marks the buttons below as not focusable for a screen reader and the
/// browser.
class RawNoFocusSemantics extends InheritedWidget {
  /// Marks the buttons in [child].
  const RawNoFocusSemantics({super.key, required super.child});

  /// Whether [context] is in one.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RawNoFocusSemantics>() != null;

  @override
  bool updateShouldNotify(RawNoFocusSemantics oldWidget) => false;
}
