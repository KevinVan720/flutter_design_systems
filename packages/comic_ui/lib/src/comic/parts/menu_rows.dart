// One current row in a ui_core menu (a menu bar's, a split button's), as in Comic's own menus. ui_core lights it
// (highlightFollowsPointer, on by default): the row the pointer moved over last or the one the keys moved to, and none
// in a menu the pointer opened until one of them moves. Comic draws that row in its one lit face, whichever lit it.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../raised.dart' show ComicMenuRowBox;
import 'glyph.dart';

/// Builds a menu row for [states]. A row under the pointer counts as focused,
/// as only one row of a menu is highlighted.
Widget comicMenuRow(
  Set<WidgetState> states,
  Widget Function(Set<WidgetState> states) builder,
) {
  final current =
      !states.contains(WidgetState.disabled) &&
      (states.contains(WidgetState.focused) ||
          states.contains(WidgetState.hovered));
  return builder({
    ...states.difference(const {WidgetState.hovered, WidgetState.focused}),
    if (current) WidgetState.focused,
  });
}

/// A menu row's [own] icon, or an empty space as wide where only others in
/// [icons] have one, so that the labels line up.
Widget? comicIconColumn(Widget? own, Iterable<Widget?> icons) =>
    own ?? (icons.any((icon) => icon != null) ? const SizedBox.shrink() : null);

/// The entries beside [entry]: [menu], or one of its submenus.
List<RawMenuEntry> _menuOf(RawMenuEntry entry, List<RawMenuEntry> menu) {
  if (menu.contains(entry)) return menu;
  for (final other in menu) {
    final found = _menuOf(entry, other.children ?? const []);
    if (found.isNotEmpty) return found;
  }
  return const [];
}

/// The row of [entry] in a menu. [iconOf] gives an icon to an entry without
/// one.
Widget comicMenuEntryRow(
  RawMenuEntry entry,
  List<RawMenuEntry> menu,
  Set<WidgetState> states, {
  Widget? Function(RawMenuEntry entry)? iconOf,
  double? arrowSize,
}) => comicMenuRow(
  states,
  (states) => ComicMenuRowBox(
    states: states,
    label: entry.labelWidget ?? Text(entry.label),
    icon: comicIconColumn(entry.leading ?? iconOf?.call(entry), [
      for (final other in _menuOf(entry, menu))
        other.leading ?? iconOf?.call(other),
    ]),
    checked: entry.checked == true,
    isDestructiveAction: entry.isDestructiveAction,
    trailing: entry.isSubmenu
        ? ComicGlyph(RawGlyph.chevronEnd, size: arrowSize ?? 18)
        : entry.shortcut == null
        ? null
        : Text(entry.shortcut!),
  ),
);
