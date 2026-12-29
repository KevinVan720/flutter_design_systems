# Over the page

## `showLacquerDialog`

Shows a dialog and gives back its answer.

`showLacquerDialog<T>(…)` gives `Future<T?>`: Lays `builder`'s dialog over the page on the app's root navigator: the page dims, the panel rises the last few pixels into place, and Escape or a tap on the dim (unless `barrierDismissible` is false) closes it.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `LacquerContextMenu`

Commands on a right click or a long press.

`LacquerContextMenu(…)`

- `required List<LacquerMenuItem> items`: What it holds.
- `required Widget child`: What it is the menu of.
- `String? semanticLabel`: What a screen reader calls the menu.
- `String? regionLabel`: What a screen reader calls the region the menu opens over, for a `child` of several parts each heard inside it; null: the words of the parts in it.
- `bool mergeSemantics = false`: Whether `child` and the menu's "Show menu" are heard as one node, the child's words and actions with the menu's: for a child that is one thing (a message, a file's tile).

## Its pieces

`LacquerMenuItem(…)`

- `required Widget label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `Widget? icon`: Its glyph, before the text.
- `bool? checked`: Whether it is the choice in force: its text heavier with a brass check at the row's end, as a select's chosen item, and a screen reader says so.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘D), after the text.
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger text colour.
