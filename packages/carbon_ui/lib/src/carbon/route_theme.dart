/// The theme of a dialog, a sheet or another route over the page.
library;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Gives a route opened from [context] the theme of that place, so that it also follows the app from light to dark
/// while it is open.
Widget Function(Widget child) carbonRouteTheme(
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
    final theme = CarbonTheme.of(context);
    return IconTheme(
      data: IconThemeData(color: theme.colors.textPrimary, size: 20),
      child: DefaultTextStyle(style: theme.textTheme.body01, child: child),
    );
  }
}
