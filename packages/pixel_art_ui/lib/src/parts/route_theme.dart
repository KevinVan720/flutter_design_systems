/// The theme of a dialog or another route over the page.
library;

import 'package:flutter/widgets.dart';

import '../grid/grid.dart';
import '../theme/theme.dart';

/// Gives a route that is opened from [context] the theme of that place.
///
/// It follows a change between light and dark while the route is open.
Widget Function(Widget child) pixelRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return (child) => themes.wrap(_RouteDefaults(child: child));
}

// The look's own text and icons. The page's come with its themes, in the colours
// of the moment the route opened.
class _RouteDefaults extends StatelessWidget {
  const _RouteDefaults({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return IconTheme(
      data: IconThemeData(
        color: theme.colors.text,
        size: PixelGrid.of(context).art(12),
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.body.copyWith(color: theme.colors.text),
        child: child,
      ),
    );
  }
}
