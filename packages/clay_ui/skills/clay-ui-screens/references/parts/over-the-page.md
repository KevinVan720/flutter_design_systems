# Over the page

## `showClayDialog`

Shows a dialog and gives back its answer.

`showClayDialog<T>(…)` gives `Future<T?>`: Shows a `ClayDialog` (or any page `builder` paints) over a dimmed background: it floats up and inflates into place.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool isAlert = false`
- `bool? barrierDismissible`

## `ClayDialogAction`

A key at the foot of a ClayDialog.

`ClayDialogAction(…)`

- `required Widget label`: Its text.
- `required VoidCallback? onPressed`: Called on a press.
- `bool isDefaultAction = false`: Whether it is the dialog's one action: the coral key.
- `bool isDestructiveAction = false`: Whether it destroys something: the danger key (with `isDefaultAction`) or danger words.

## `ClayContextMenu`

Commands on a right click or a long press.

`ClayContextMenu(…)`

- `required List<ClayMenuItem> items`: What it holds.
- `required Widget child`: What it is the menu of.
- `String? semanticLabel`: What a screen reader calls the menu.

## Its pieces

`ClayMenuItem(…)`

- `required Widget label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `Widget? icon`: Its glyph, before the text: an `Icon` or any widget.
- `bool? checked`: Whether it is the choice in force: its text in the accent's colour with a check at the row's end, as a select's chosen item, and a screen reader says so.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘D).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger text colour.
