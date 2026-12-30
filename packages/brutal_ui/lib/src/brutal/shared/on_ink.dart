/// Themes for what is on a selected row and what opens from it.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Keeps the theme of the page for a menu or a popover that opens from a selected row, whose own theme has the colours
/// turned over.
class BrutalInkScope extends InheritedWidget {
  /// Keeps the theme [page] for [child].
  const BrutalInkScope({super.key, required this.page, required super.child});

  /// The theme of the page.
  final BrutalThemeData page;

  @override
  bool updateShouldNotify(BrutalInkScope old) => page != old.page;
}

/// Builds [builder] with the theme of the page, for a menu or a popover opened from a selected row ([BrutalInkScope]).
Widget brutalOnPage(BuildContext context, WidgetBuilder builder) {
  final page = context
      .dependOnInheritedWidgetOfExactType<BrutalInkScope>()
      ?.page;
  return page == null
      ? builder(context)
      : BrutalTheme(
          data: page,
          child: Builder(builder: builder),
        );
}
