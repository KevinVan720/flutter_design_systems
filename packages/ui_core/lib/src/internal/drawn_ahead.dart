import 'package:flutter/widgets.dart';

/// Marks [child] as drawn ahead of time, not shown yet.
class DrawnAhead extends InheritedWidget {
  /// Marks [child].
  const DrawnAhead({required super.child, super.key});

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DrawnAhead>() != null;

  @override
  bool updateShouldNotify(DrawnAhead oldWidget) => false;
}
