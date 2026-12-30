// Marks the ground a ComicLetteringScope letters, for the parts that draw on it and for what opens from them.
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Tells [child] that it is on a coloured background, so that its focus doesn't
/// put another one behind the text.
class ComicLettered extends InheritedWidget {
  /// [child] is on a coloured background, in a page with the theme [page].
  const ComicLettered({
    super.key,
    required ComicThemeData this.page,
    required super.child,
  });

  /// [child] is on the page again.
  const ComicLettered.off({super.key, required super.child}) : page = null;

  /// The theme of the page; null when there is no coloured background.
  final ComicThemeData? page;

  /// Whether [context] is on a coloured background.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ComicLettered>()?.page != null;

  /// The theme of the page around the coloured background at [context]; null
  /// when there is none.
  static ComicThemeData? pageOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicLettered>()?.page;

  @override
  bool updateShouldNotify(ComicLettered oldWidget) => page != oldWidget.page;
}

/// [child] in the theme [page], for a menu or a panel that opens from a
/// coloured background. When [page] is null, [child] as it is.
Widget comicOnPage(ComicThemeData? page, Widget child) => page == null
    ? child
    : ComicTheme(
        data: page,
        child: ComicLettered.off(child: child),
      );
