/// The theme of what opens above a page. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Gives what is opened from [context] the theme that [context] has, also when that changes while it is open.
Widget Function(Widget child) cyberdeckRouteTheme(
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
    final theme = CyberdeckTheme.of(context);
    return IconTheme(
      data: IconThemeData(color: theme.colors.text, size: 20),
      child: DefaultTextStyle(style: theme.textTheme.body, child: child),
    );
  }
}
