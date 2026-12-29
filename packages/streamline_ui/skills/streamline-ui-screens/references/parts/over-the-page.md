# Over the page

## `showStreamlineDialog`

Opens a dialog and waits for its answer.

`showStreamlineDialog<T>(…)` gives `Future<T?>`: Shows a `StreamlineDialog` (or whatever `builder` builds) over a dark scrim, as ui_core's modal dialog: focus held inside, Escape and a tap on the scrim close it unless `barrierDismissible` is false, and a screen reader hears it as a dialog (`isAlert` for an alert).

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `StreamlineSheet`

The plate of a bottom sheet: a grip, a title, its content.

`StreamlineSheet(…)`

- `required Widget child`: What the sheet holds.
- `Widget? title`: Its heading.
- `List<Widget> footer = const []`: Keys at its foot, the leading action last.
- `VoidCallback? onClose`: Shows a close key in the heading that calls this.
- `ScrollController? scrollController`: The scroll controller a draggable sheet hands its content.

## `StreamlineSideSheet`

The plate of a side sheet.

`StreamlineSideSheet(…)`

- `required Widget child`: What the sheet holds.
- `Widget? title`: Its heading.
- `List<Widget> footer = const []`: Keys at its foot, the leading action last.
- `VoidCallback? onClose`: Shows a close key in the heading that calls this.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge it slides in from.

## `StreamlineContextMenu`

Commands on a right click or a long press.

`StreamlineContextMenu(…)`

- `required List<StreamlineMenuEntry> entries`: The menu's entries.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: What a screen reader calls the menu.

## Its pieces

`StreamlineMenuEntry(…)`

- `required String label`: Its words.
- `Widget? labelWidget`: Its words as a widget, such as a `StreamlineSwap` that changes while the menu is open; a screen reader hears `label`.
- `VoidCallback? onPressed`: Called when chosen; null turns it off.
- `Widget? icon`: An icon before the words.
- `bool? checked`: Whether it is the choice in force: a check at its end, and a screen reader says so.
- `String? shortcut`: A keyboard shortcut shown after the words.
- `bool isDestructiveAction = false`: Whether the action destroys something.
- `List<StreamlineMenuEntry>? children`: A submenu's entries, for a `StreamlineMenuBar` or a `StreamlineContextMenu`; a `StreamlineMenu` opens none.

`StreamlineMenuEntry.divider(…)`: A line between groups of entries. Without `label`, `labelWidget`, `onPressed`, `icon`, `checked`, `shortcut`, `isDestructiveAction`, `children`.
