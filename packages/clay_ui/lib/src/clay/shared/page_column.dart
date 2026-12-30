/// The width of a page's content, for the bar at its top.
library;

import 'package:flutter/widgets.dart';

/// Tells the bar at the top how wide the page's content is, so that its title
/// and buttons align with it.
class ClayPageColumn extends InheritedWidget {
  /// A page whose content is at most [maxWidth] wide.
  const ClayPageColumn({
    super.key,
    required this.maxWidth,
    required super.child,
  });

  /// The largest width of the content; null uses the usual one.
  final double? maxWidth;

  /// The largest width of the content of the page round [context]; null for the
  /// usual one.
  static double? maxWidthOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClayPageColumn>()?.maxWidth;

  @override
  bool updateShouldNotify(ClayPageColumn oldWidget) =>
      oldWidget.maxWidth != maxWidth;
}

/// [child] in a column of at most [maxWidth], at the start of the page.
/// [margin] is the space that [child] keeps at its sides.
Widget clayOwnColumn({
  required double margin,
  required double? maxWidth,
  double? heightFactor,
  required Widget child,
}) {
  final width = maxWidth;
  if (width == null) return child;
  return Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: heightFactor,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width + 2 * margin),
      child: child,
    ),
  );
}
