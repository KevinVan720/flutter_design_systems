import 'package:flutter/widgets.dart';

/// Marks a row with a second button in it, so that the whole row changes its
/// colour together.
class CivicRowHover extends InheritedWidget {
  /// Marks [child] as such a row.
  const CivicRowHover({super.key, required super.child});

  /// Whether [context] is in such a row.
  static bool inRow(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CivicRowHover>() != null;

  @override
  bool updateShouldNotify(CivicRowHover oldWidget) => false;
}
