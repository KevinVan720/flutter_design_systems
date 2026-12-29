/// The theme of a route that stands over the page. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Dresses a route opened from [context]: in the app's theme as it is at every
/// moment, or in the theme that stands between the app and [context].
///
/// A copy of the theme, read as the route opens, leaves a dialog light in an app
/// that turns dark under it.
Widget Function(Widget child) neumorphicRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return (child) => themes.wrap(NeumorphicRouteDefaults(child: child));
}

/// The look's own text and icons round [child]. The page's come with its themes,
/// in the colours of the moment the route opened. Not exported.
class NeumorphicRouteDefaults extends StatelessWidget {
  /// [child] in the text and the icons of the theme round it.
  const NeumorphicRouteDefaults({super.key, required this.child});

  /// What stands on the route.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    return IconTheme(
      data: IconThemeData(color: theme.colors.text, size: 20),
      child: DefaultTextStyle(style: theme.textTheme.body, child: child),
    );
  }
}
