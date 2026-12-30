/// The theme of a route above the page.
library;

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Gives a route opened from [context] the theme that [context] has, also when it changes while the route is open.
Widget Function(Widget child) auroraRouteTheme(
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
    final theme = AuroraTheme.of(context);
    return IconTheme(
      data: IconThemeData(
        color: theme.colors.ink,
        size: 18,
        applyTextScaling: true,
      ),
      child: DefaultTextStyle(style: theme.textTheme.body, child: child),
    );
  }
}
