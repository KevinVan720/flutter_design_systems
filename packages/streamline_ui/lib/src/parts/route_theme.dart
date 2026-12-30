/// The theme of a route over the page. Not exported.
library;

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Gives a route opened from [context] the app's theme, or the one between the app and [context]. The route follows it
/// when it changes, so an open dialog also turns dark when the app does.
Widget Function(Widget child) streamlineRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final themes = InheritedTheme.capture(
    from: streamlineThemesFrom(context),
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
    final theme = StreamlineTheme.of(context);
    return IconTheme(
      data: IconThemeData(
        color: theme.colors.ink,
        size: 20,
        applyTextScaling: true,
      ),
      child: DefaultTextStyle(style: theme.textTheme.body, child: child),
    );
  }
}
