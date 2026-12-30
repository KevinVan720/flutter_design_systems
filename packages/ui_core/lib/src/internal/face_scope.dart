/// Tells a widget that it is inside a button with a name.
library;

import 'package:flutter/widgets.dart';

/// Marks [child] as the visible box of a button with a name, for a screen
/// reader.
class FaceScope extends InheritedWidget {
  /// Marks [child].
  const FaceScope({super.key, required super.child});

  /// Whether [context] is in one.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FaceScope>() != null;

  @override
  bool updateShouldNotify(FaceScope oldWidget) => false;
}
