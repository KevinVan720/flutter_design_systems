/// Keeps the theme in what opens over the page, such as a dialog. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Gives what opens from [context] the theme round [context], or the app's. It
/// follows later changes, such as when the app turns dark while a dialog is
/// open.
Widget Function(Widget child) lacquerRouteTheme(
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
    final theme = LacquerTheme.of(context);
    return IconTheme(
      data: IconThemeData(color: theme.colors.text, size: 20),
      child: DefaultTextStyle(style: theme.textTheme.body, child: child),
    );
  }
}
