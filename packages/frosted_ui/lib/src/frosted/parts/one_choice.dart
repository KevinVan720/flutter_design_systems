/// Marks controls of which only one can be selected.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Marks the controls in [child] as a group in which only one can be selected,
/// as segments or filter chips. A screen reader reads them as radio buttons.
/// They are one Tab stop, and the arrow keys select the next one. For Frosted's
/// own components.
class FrostedOneChoice extends StatelessWidget {
  /// Marks the controls in [child] as one group.
  const FrostedOneChoice({super.key, required this.child});

  /// The controls.
  final Widget child;

  /// Whether [context] is in such a group.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OneChoiceScope>() != null;

  @override
  Widget build(BuildContext context) =>
      RawRovingFocusGroup(child: _OneChoiceScope(child: child));
}

class _OneChoiceScope extends InheritedWidget {
  const _OneChoiceScope({required super.child});

  @override
  bool updateShouldNotify(_OneChoiceScope oldWidget) => false;
}
