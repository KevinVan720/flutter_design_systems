import 'package:flutter/widgets.dart';

/// Says of [child] that it is drawn ahead, unseen and for two frames alone: what
/// would wait for the page to rest does its work in the second.
class DrawnAhead extends InheritedWidget {
  /// Marks [child].
  const DrawnAhead({required super.child, super.key});

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DrawnAhead>() != null;

  @override
  bool updateShouldNotify(DrawnAhead oldWidget) => false;
}
