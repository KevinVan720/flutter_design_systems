/// The theme of dialogs, sheets and menus. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Gives what opens from [context] the theme round [context], or the app's. It follows later changes, such as when the
/// app turns dark while a dialog is open.
Widget Function(Widget child) neumorphicRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return (child) => themes.wrap(NeumorphicRouteDefaults(child: child));
}

/// The text and icon styles of a dialog, a sheet or a menu. Not exported.
class NeumorphicRouteDefaults extends StatelessWidget {
  /// The [child] in the text and icon styles of the theme.
  const NeumorphicRouteDefaults({super.key, required this.child});

  /// The content.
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
