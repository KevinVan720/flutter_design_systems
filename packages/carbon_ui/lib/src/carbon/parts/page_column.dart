/// The width of a page's content, for the bar above it.
library;

import 'package:flutter/widgets.dart';

/// Tells the bar at the top how wide the page's content is, so that its title
/// and buttons align with it.
class CarbonPageColumn extends InheritedWidget {
  /// A page whose content is at most [maxWidth] wide.
  const CarbonPageColumn({
    super.key,
    required this.maxWidth,
    required super.child,
  });

  /// The greatest width of the content.
  final double maxWidth;

  /// The greatest width of the content at [context], or null outside a page.
  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CarbonPageColumn>()?.maxWidth;

  @override
  bool updateShouldNotify(CarbonPageColumn old) => maxWidth != old.maxWidth;
}
