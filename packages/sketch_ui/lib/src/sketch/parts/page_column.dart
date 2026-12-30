/// Tells the bar at the top of a page how wide the content is.
library;

import 'package:flutter/widgets.dart';

/// Tells the bar at the top how wide the page's content is, so that its title
/// and buttons align with it.
class SketchPageColumn extends InheritedWidget {
  /// A page whose content is at most [maxWidth] wide.
  const SketchPageColumn({
    super.key,
    required this.maxWidth,
    this.alignment = Alignment.topCenter,
    required super.child,
  });

  /// The largest width of the content.
  final double maxWidth;

  /// Where the content is in a wider window.
  final AlignmentGeometry alignment;

  /// The values of the page round [context]; null outside a page.
  static SketchPageColumn? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SketchPageColumn>();

  @override
  bool updateShouldNotify(SketchPageColumn old) =>
      maxWidth != old.maxWidth || alignment != old.alignment;
}
