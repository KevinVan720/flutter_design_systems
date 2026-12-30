/// The theme of a dialog or another route over the page.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Comic's text style and icons for a dialog or another route.
class ComicRouteDefaults extends StatelessWidget {
  /// [child] with the text style and the icons of the theme around it.
  const ComicRouteDefaults({super.key, required this.child});

  /// The content of the route.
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
