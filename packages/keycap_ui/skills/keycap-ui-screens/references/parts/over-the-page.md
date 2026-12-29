# Over the page

## `showKeycapDialog`

Shows a dialog and gives back its answer.

`showKeycapDialog<T>(…)` gives `Future<T?>`: Lays `builder`'s dialog over the keyboard on the app's root navigator: the keyboard dims, the panel settles down onto it, and Escape or a tap on the dim closes it.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `KeycapContextMenu`

Commands on a right click or a long press.

`KeycapContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows.
- `required Widget child`: What it opens over.
- `String? semanticLabel`: The menu's name, for a screen reader.
- `String? regionLabel`: What a screen reader calls the region the menu opens over, for a `child` of several parts each heard inside it; null: the words of the parts in it.
- `bool mergeSemantics = false`: Whether `child` and the menu's "Show menu" are heard as one node, the child's words and actions with the menu's: for a child that is one thing (a message, a file's tile).
