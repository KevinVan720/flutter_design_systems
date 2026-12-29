/// The theme of a route that stands over the page. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'shared/on_ink.dart';
import 'theme.dart';

/// Dresses a route opened from [context]: in the app's theme as it is at every
/// moment, or in the theme that stands between the app and [context].
///
/// A copy of the theme, read as the route opens, leaves a dialog light in an app
/// that turns dark under it. From a control on a row's ink the page's theme
/// counts, not the ink's.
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
