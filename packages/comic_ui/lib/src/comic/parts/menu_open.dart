// Whether the menu a ComicMenuAnchor opens is up, for the anchor it builds: a select's field announces it, expanded
// while its list is open and collapsed otherwise, as a screen reader expects of a select.
import 'package:flutter/widgets.dart';

/// Tells the widgets below it whether the menu of the `ComicMenuAnchor` around
/// them is open.
class ComicMenuOpen extends InheritedWidget {
  /// Creates a [ComicMenuOpen].
  const ComicMenuOpen({super.key, required this.open, required super.child});

  /// Whether the menu is open.
  final bool open;

  /// Whether the menu around [context] is open; null when there is none.
  static bool? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicMenuOpen>()?.open;

  @override
  bool updateShouldNotify(ComicMenuOpen oldWidget) => open != oldWidget.open;
}
