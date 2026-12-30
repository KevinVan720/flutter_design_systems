/// Marks options of which only one can be selected.
library;

import 'package:flutter/widgets.dart';

/// Tells the pressables below that only one of them can be selected, so that a
/// screen reader gets them as radio buttons.
class Fluent2OneChoice extends InheritedWidget {
  /// Marks the options in [child].
  const Fluent2OneChoice({super.key, required super.child});

  /// Whether [context] is among such options.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2OneChoice>() != null;

  @override
  bool updateShouldNotify(Fluent2OneChoice oldWidget) => false;
}
