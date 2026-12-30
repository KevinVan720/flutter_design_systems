import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells the pages how much of their start the navigation pane covers.
class Fluent2SideInset extends InheritedWidget {
  /// Tells the pages below about [inset].
  const Fluent2SideInset({
    required this.inset,
    required super.child,
    super.key,
  });

  /// The width the pane covers.
  final double inset;

  /// The width covered here, or 0.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2SideInset>()?.inset ??
      0;

  @override
  bool updateShouldNotify(Fluent2SideInset oldWidget) =>
      inset != oldWidget.inset;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('inset', inset));
  }
}
