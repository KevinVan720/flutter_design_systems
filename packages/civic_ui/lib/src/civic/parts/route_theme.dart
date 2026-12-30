/// The theme for dialogs, sheets and menus.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Gives a dialog, a sheet or a menu the theme of [context], also when that changes while it is open.
Widget Function(Widget child) civicRouteTheme(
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
    final theme = CivicTheme.of(context);
    return IconTheme(
      data: IconThemeData(color: theme.textPrimary, size: 24),
      child: DefaultTextStyle(
        style: CivicTheme.textOf(context).body,
        child: child,
      ),
    );
  }
}
