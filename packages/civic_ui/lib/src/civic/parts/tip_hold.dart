/// Hides a tooltip while its button has a menu open.
library;

import 'package:flutter/widgets.dart';

/// Tells the tooltips below it whether their button's menu is open.
class CivicTipHold extends InheritedWidget {
  /// Hides the tooltips in [child] while [held].
  const CivicTipHold({super.key, required this.held, required super.child});

  /// Whether the menu is open.
  final bool held;

  /// Whether the tooltips at [context] are hidden.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CivicTipHold>()?.held ?? false;

  @override
  bool updateShouldNotify(CivicTipHold oldWidget) => oldWidget.held != held;
}
