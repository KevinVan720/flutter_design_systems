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

/// The row of [entry] in a menu bar's menu or a context menu, in [states]: its glyph ([icon] where it brings none of its
/// own), its words, its check, and its submenu's arrow or its shortcut at the end.
Widget comicMenuEntryRow(
  RawMenuEntry entry,
  Set<WidgetState> states, {
  Widget? icon,
  double? arrowSize,
}) => comicMenuRow(
  states,
  (states) => ComicMenuRowBox(
    states: states,
    label: entry.labelWidget ?? Text(entry.label),
    icon: entry.leading ?? icon,
    checked: entry.checked == true,
    isDestructiveAction: entry.isDestructiveAction,
    trailing: entry.isSubmenu
        ? ComicGlyph(RawGlyph.chevronEnd, size: arrowSize ?? 18)
        : entry.shortcut == null
        ? null
        : Text(entry.shortcut!),
  ),
);
