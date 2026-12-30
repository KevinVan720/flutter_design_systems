# Over the page

## `showComicDialog`

Shows a dialog and gives back its answer.

`showComicDialog<T>(context, …)` gives `Future<T?>`: Opens a dialog and completes with the value given to `Navigator.pop`.

- `BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool useRootNavigator = true`
- `String? closeLabel`

## `ComicSwitchRow`

A setting in one row with its switch.

`ComicSwitchRow(…)`

- `required Widget label`: The label, also the name for a screen reader.
- `Widget? note`: A quieter text below the label.
- `required bool value`: Whether the switch is on.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `bool? isFirst`: Whether it is the first of a list and has no line above it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `ComicContextMenu`

Commands on a right click or a long press.

`ComicContextMenu(…)`

- `required List<RawMenuEntry> entries`: The entries, in order.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name for a screen reader.
