/// The theme of a route that stands over the page. Not exported.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Comic's own text and icons round [child]. The page's come with the themes a route takes along, in the colours of the
/// moment it opened. Not exported.
class ComicRouteDefaults extends StatelessWidget {
  /// [child] in the text and the icons of the theme round it.
  const ComicRouteDefaults({super.key, required this.child});

  /// What stands on the route.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ComicTheme.of(context);
    return IconTheme(
      data: IconThemeData(color: theme.colors.text, size: 22),
      child: DefaultTextStyle(style: theme.type.body, child: child),
    );
  }
}
