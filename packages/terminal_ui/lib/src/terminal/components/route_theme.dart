/// The theme of a route that stands over the page. Not exported.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Dresses a route opened from [context]: in the app's theme as it is at every
/// moment, or in the theme that stands between the app and [context].
Widget Function(Widget child) termRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return (child) => themes.wrap(_RouteDefaults(child: child));
}

// Terminal's own text. The page's comes with its themes, in the colours of the
// moment the route opened.
class _RouteDefaults extends StatelessWidget {
  const _RouteDefaults({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      DefaultTextStyle(style: TermTheme.of(context).textStyle, child: child);
}

/// The ground of the screen laid thinly over the page behind a dialog, a sheet
/// or a palette, coming in with [animation]. Not exported.
class TermVeil extends StatelessWidget {
  /// A veil that comes in with [animation].
  const TermVeil({super.key, required this.animation});

  /// How far the surface over it has come in.
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: Curves.ease)),
    child: ColoredBox(
      color: TermTheme.of(context).background.withValues(alpha: 0.72),
      child: const SizedBox.expand(),
    ),
  );
}
