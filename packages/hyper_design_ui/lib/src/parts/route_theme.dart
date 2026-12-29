/// The theme of a route that stands over the page. Not exported.
library;

import 'package:flutter/widgets.dart';

import '../face/scene.dart';
import '../theme/theme.dart';

/// Dresses a route opened from [context]: in the app's theme as it is at every
/// moment, or in the theme that stands between the app and [context].
///
/// A copy of the theme, read as the route opens, leaves a dialog light in an app
/// that turns dark under it.
Widget Function(Widget child) hyperRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final (:from, :backdrop) = hyperThemesFrom(context);
  final themes = InheritedTheme.capture(from: from, to: navigator.context);
  return (child) {
    final page = _RouteDefaults(child: child);
    return themes.wrap(
      backdrop == null
          ? page
          // From a scene, as the scene makes the theme of the moment.
          : Builder(
              builder: (context) => HyperTheme(
                data: HyperTheme.of(context).onScene(backdrop.shade),
                child: page,
              ),
            ),
    );
  };
}

// The look's own text and icons. The page's come with its themes, in the colours
// of the moment the route opened.
class _RouteDefaults extends StatelessWidget {
  const _RouteDefaults({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    return IconTheme(
      data: IconThemeData(
        color: theme.colors.ink,
        size: 22,
        applyTextScaling: true,
      ),
      child: DefaultTextStyle(style: theme.textTheme.body, child: child),
    );
  }
}
