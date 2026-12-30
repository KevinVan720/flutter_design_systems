/// The theme of what opens above a page.
library;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Gives what opens from [context] the theme there. It changes with the app's theme while it is open.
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

/// The text and icon styles of a dialog, a sheet or a menu.
class RetroDesktopRouteDefaults extends StatelessWidget {
  /// Around [child].
  const RetroDesktopRouteDefaults({super.key, required this.child});

  /// What is in it.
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
