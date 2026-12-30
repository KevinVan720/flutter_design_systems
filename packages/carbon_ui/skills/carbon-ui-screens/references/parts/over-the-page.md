# Over the page

## `showCarbonDialog`

Shows a dialog and returns its answer.

`showCarbonDialog<T>(…)` gives `Future<T?>`: Shows the dialog that `builder` returns, usually a `CarbonDialog`.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `CarbonContextMenu`

Commands on a right click or a long press.

`CarbonContextMenu(…)`

- `required List<CarbonMenuItem> items`: The items.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`CarbonMenuItem(…)`

- `required String label`: Its label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it has a checkmark, for a menu of choices; null for an item that isn't a choice.
- `String? shortcut`: Its keyboard shortcut as a text, such as "⌘D".
- `bool isDestructiveAction = false`: Whether it deletes something: it is red under the mouse.
