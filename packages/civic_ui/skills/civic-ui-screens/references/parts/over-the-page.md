# Over the page

## `showCivicDialog`

Shows a dialog and gives back its answer.

`showCivicDialog<T>(…)` gives `Future<T?>`: Opens `builder`'s `CivicDialog` over the page, on a scrim of text colour, and returns what it closes with: ui_core's `RawModalDialogRoute`, Civic's painting.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool useRootNavigator = true`

## `CivicContextMenu`

Commands on a right click or a long press.

`CivicContextMenu(…)`

- `required List<RawMenuEntry> entries`: The commands, top to bottom; `RawMenuEntry.divider` starts a group.
- `required Widget child`: What it is the menu of.
- `String? semanticLabel`: What a screen reader calls the menu.
