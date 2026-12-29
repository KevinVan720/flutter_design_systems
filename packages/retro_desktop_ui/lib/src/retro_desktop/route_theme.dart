/// The theme of a route that stands over the page. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Dresses a route opened from [context]: in the app's theme as it is at every
/// moment, or in the theme that stands between the app and [context].
///
/// A copy of the theme, read as the route opens, leaves a dialog light in an app
/// that turns dark under it.
Widget Function(Widget child) retroDesktopRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final themes = InheritedTheme.capture(
    from: retroDesktopThemesFrom(context),
    to: navigator.context,
  );
  return (child) => themes.wrap(RetroDesktopRouteDefaults(child: child));
}

/// The look's own text and icons round [child]. The page's come with its themes,
/// in the colours of the moment the route opened. Not exported.
class RetroDesktopRouteDefaults extends StatelessWidget {
  /// [child] in the text and the icons of the theme round it.
  const RetroDesktopRouteDefaults({super.key, required this.child});

  /// What stands on the route.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = RetroDesktopTheme.of(context);
    return IconTheme(
      data: IconThemeData(color: theme.colors.text),
      child: DefaultTextStyle(
        style: theme.textTheme.body.copyWith(color: theme.colors.text),
        child: child,
      ),
    );
  }
}
