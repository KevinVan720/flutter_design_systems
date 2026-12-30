/// The theme of dialogs and sheets.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Gives a route the theme at [context].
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

/// What dims the page behind a dialog or a sheet.
class TermVeil extends StatelessWidget {
  /// Dims the page with [animation].
  const TermVeil({super.key, required this.animation});

  /// How far the dialog has opened.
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
