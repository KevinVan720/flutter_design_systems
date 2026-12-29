# Over the page

## `showComicDialog`

Shows a dialog and gives back its answer.

`showComicDialog<T>(context, …)` gives `Future<T?>`: Shows a dialog and returns the result passed to `Navigator.pop`.

- `BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool useRootNavigator = true`
- `String? closeLabel`

## `ComicSwitchRow`

A setting in one row with its switch.

`ComicSwitchRow(…)`

- `required Widget label`
- `Widget? note`: Secondary explanatory text.
- `required bool value`: Whether the switch is on.
- `ValueChanged<bool>? onChanged`: Reports a new value; null disables changes.
- `bool? isFirst`: No rule above: the first row of a list.
- `FocusNode? focusNode`: Caller-owned focus for the row as one switch.
- `bool autofocus = false`

## `ComicContextMenu`

Commands on a right click or a long press.

`ComicContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order; `RawMenuEntry.divider` rules between groups.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: What a screen reader calls the menu.
