/// The column a [SketchScreen] holds its page to, for the top bar over it.
library;

import 'package:flutter/widgets.dart';

/// The widest a page's content stands ([maxWidth], inside the page's
/// margins) and where it stands in a wider window ([alignment]), told to the
/// top bar over it so its title and its keys keep to the same column.
class SketchPageColumn extends InheritedWidget {
  /// A page held to [maxWidth].
  const SketchPageColumn({
    super.key,
    required this.maxWidth,
    this.alignment = Alignment.topCenter,
    required super.child,
  });

  /// The widest the page's content stands.
  final double maxWidth;

  /// Where the column stands in a wider window.
  final AlignmentGeometry alignment;

  /// The column of the page at [context], or null outside a page.
  static SketchPageColumn? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SketchPageColumn>();

  @override
  bool updateShouldNotify(SketchPageColumn old) =>
      maxWidth != old.maxWidth || alignment != old.alignment;
}
