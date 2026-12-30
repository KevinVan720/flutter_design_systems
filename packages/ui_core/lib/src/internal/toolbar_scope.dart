// Marks the controls under a RawToolbar: a roving group among them (a
// segmented button in a toolbar) hands an arrow past its ends on to the
// toolbar instead of going round.
import 'package:flutter/widgets.dart';

/// Marks the controls in a RawToolbar.
class ToolbarScope extends InheritedWidget {
  /// Marks [child].
  const ToolbarScope({super.key, required super.child});

  /// Whether [context] is in a RawToolbar.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ToolbarScope>() != null;

  @override
  bool updateShouldNotify(ToolbarScope oldWidget) => false;
}
