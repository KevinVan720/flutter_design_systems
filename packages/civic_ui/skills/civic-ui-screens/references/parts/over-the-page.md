# Over the page

## `showCivicDialog`

Shows a dialog and gives back its answer.

`showCivicDialog<T>(…)` gives `Future<T?>`: Opens a `CivicDialog` and returns what it is closed with; null when the user closes it another way.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool useRootNavigator = true`

## `CivicContextMenu`

Commands on a right click or a long press.

`CivicContextMenu(…)`

- `required List<RawMenuEntry> entries`: The commands, in order; `RawMenuEntry.divider` is a line between two groups.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name of the menu for a screen reader.
