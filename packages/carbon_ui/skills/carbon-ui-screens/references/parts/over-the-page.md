# Over the page

## `showCarbonDialog`

Shows a dialog and gives back its answer.

`showCarbonDialog<T>(…)` gives `Future<T?>`: Lays `builder`'s dialog over the page on the app's root navigator: the page dims, the dialog settles onto it, and Escape or a tap on the dim (unless `barrierDismissible` is false) closes it.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `CarbonContextMenu`

Commands on a right click or a long press.

`CarbonContextMenu(…)`

- `required List<CarbonMenuItem> items`: What it holds.
- `required Widget child`: What it is the menu of.
- `String? semanticLabel`: What a screen reader calls the menu.

## Its pieces

`CarbonMenuItem(…)`

- `required String label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `Widget? icon`: Its glyph, before the text.
- `bool? checked`: Whether it is the choice in force: a checkmark at its start, where every row of a menu with choices keeps a column for it, and a screen reader says so.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘D), after the text.
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger text colour.
