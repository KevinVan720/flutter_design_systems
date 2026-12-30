/// The theme of a dialog or another route over the page.
library;

import 'package:flutter/widgets.dart';

import 'shared/on_ink.dart';
import 'theme.dart';

/// Gives a route opened from [context] the theme there, and keeps it up to date: when the app changes to dark mode, an
/// open dialog does too.
///
/// Opened from a selected row, it gets the theme of the page.
Widget Function(Widget child) brutalRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final themes = InheritedTheme.capture(
    from:
        context.getElementForInheritedWidgetOfExactType<BrutalInkScope>() ??
        context,
    to: navigator.context,
  );
  return (child) => themes.wrap(_RouteDefaults(child: child));
}

// The look's own text and icons. The page's come with its themes, in the colours
// of the moment the route opened.
class _RouteDefaults extends StatelessWidget {
  const _RouteDefaults({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return IconTheme(
      data: IconThemeData(color: theme.colors.foreground, size: 20),
      child: DefaultTextStyle(style: theme.textTheme.body, child: child),
    );
  }
}
