import 'package:flutter/widgets.dart';

/// Tells a swipe row that it stands in a list group, whose surface it then
/// shares.
class StudioGroupPane extends InheritedWidget {
  /// Marks [child] as the rows of a list group.
  const StudioGroupPane({required super.child, super.key});

  /// Whether [context] is in a list group.
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StudioGroupPane>() != null;

  @override
  bool updateShouldNotify(StudioGroupPane oldWidget) => false;
}
