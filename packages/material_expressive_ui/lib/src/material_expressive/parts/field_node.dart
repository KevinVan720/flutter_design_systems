/// Tells a text field that it belongs to a select.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells the text fields in it whether the list of their select is open, for a
/// screen reader.
class ExpressiveFieldNodeHost extends InheritedWidget {
  /// Fields in [child] whose list is [expanded].
  const ExpressiveFieldNodeHost({
    required this.expanded,
    required super.child,
    super.key,
  });

  /// Whether the list is open.
  final bool expanded;

  /// Whether the list is open; null for a field that belongs to no select.
  static bool? expandedOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ExpressiveFieldNodeHost>()
      ?.expanded;

  @override
  bool updateShouldNotify(ExpressiveFieldNodeHost oldWidget) =>
      expanded != oldWidget.expanded;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('expanded', value: expanded, ifTrue: 'expanded'),
    );
  }
}
