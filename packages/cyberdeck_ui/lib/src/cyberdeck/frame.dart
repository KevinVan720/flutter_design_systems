// The rows of a CyberdeckDataFrame, which has no padding of its own: its
// rows carry its inset and share its trailing column.

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Tells the rows of a `CyberdeckDataFrame` how far they are from its sides,
/// and how wide their last column is.
class CyberdeckDataFrameScope extends InheritedWidget {
  /// Marks [child] as the rows of a frame.
  const CyberdeckDataFrameScope({
    super.key,
    required this.trailingWidth,
    required super.child,
  });

  /// The width of the last column, or null.
  final double? trailingWidth;

  /// The distance from the sides of the frame to a row's text.
  static const double rowInset = CyberdeckSpacing.regular;

  /// The width of the last column in the nearest frame, or null.
  static double? trailingWidthOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<CyberdeckDataFrameScope>()
      ?.trailingWidth;

  /// [rowInset] for a row in a frame, and 0 elsewhere.
  static double insetOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CyberdeckDataFrameScope>() ==
          null
      ? 0
      : rowInset;

  @override
  bool updateShouldNotify(CyberdeckDataFrameScope old) =>
      old.trailingWidth != trailingWidth;
}
