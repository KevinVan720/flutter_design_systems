import 'package:flutter/widgets.dart';

/// Marks a top bar's actions, so an icon button among them gets a border.
class MinimalBarActions extends InheritedWidget {
  /// [child] as a top bar's actions.
  const MinimalBarActions({super.key, required super.child});

  /// Whether [context] is among a top bar's actions.
  static bool contains(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MinimalBarActions>() != null;

  @override
  bool updateShouldNotify(MinimalBarActions oldWidget) => false;
}
