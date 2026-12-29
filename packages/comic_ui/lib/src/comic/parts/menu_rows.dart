// One current row in a ui_core menu (a menu bar's, a split button's), as in Comic's own menus. ui_core lights it
// (highlightFollowsPointer, on by default): the row the pointer moved over last or the one the keys moved to, and none
// in a menu the pointer opened until one of them moves. Comic draws that row in its one lit face, whichever lit it.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../raised.dart' show ComicMenuRowBox;
import 'glyph.dart';

/// A ui_core menu row's surface, built by [builder] for the states it shows: the current row (hovered or focused, which
/// ui_core gives one row of a menu at most) as focused, Comic's one highlighted part, and nothing else of the pointer's or the
/// keys'.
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

/// A row's [own] icon. Where it has none and another of its menu's [icons] is there, an empty place as wide, so that
/// the words of a menu start at one edge.
Widget? comicIconColumn(Widget? own, Iterable<Widget?> icons) =>
    own ?? (icons.any((icon) => icon != null) ? const SizedBox.shrink() : null);

/// The entries of the menu that [entry] stands in: [menu] or a submenu of it.
List<RawMenuEntry> _menuOf(RawMenuEntry entry, List<RawMenuEntry> menu) {
  if (menu.contains(entry)) return menu;
  for (final other in menu) {
    final found = _menuOf(entry, other.children ?? const []);
    if (found.isNotEmpty) return found;
  }
  return const [];
}

/// The row of [entry] of [menu] or a submenu of it, a menu bar's or a context menu's, in [states]: its glyph ([iconOf]
/// says what stands for one that brings none of its own), its words, its check, and its submenu's arrow or its shortcut
/// at the end.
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
