import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How much of a page is below the glass of the sidebar on a desktop. The
/// content of the page begins after [inset], but its background goes on below
/// the sidebar. For Frosted's own components.
class FrostedSideInset extends InheritedWidget {
  /// Tells the pages in its child the [inset].
  const FrostedSideInset({
    required this.inset,
    required super.child,
    super.key,
  });

  /// The width of the sidebar.
  final double inset;

  /// The width of the sidebar over the page at [context]; 0 without one, as on
  /// a phone or in a sheet.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedSideInset>()?.inset ??
      0;

  @override
  bool updateShouldNotify(FrostedSideInset oldWidget) =>
      inset != oldWidget.inset;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('inset', inset));
  }
}
