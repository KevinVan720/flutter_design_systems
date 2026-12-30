# Over the page

## `showKeycapDialog`

Shows a dialog and gives back its answer.

`showKeycapDialog<T>(…)` gives `Future<T?>`: Shows a dialog over the page, usually a `KeycapDialog`, and completes with the value it is closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `KeycapContextMenu`

Commands on a right click or a long press.

`KeycapContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order.
- `required Widget child`: The widget the menu is for.
- `String? semanticLabel`: The name for a screen reader.
- `String? regionLabel`: The name for a screen reader of a `child` that holds several things; null uses the text in it.
- `bool mergeSemantics = false`: Whether a screen reader gets `child` and its menu as one item.
