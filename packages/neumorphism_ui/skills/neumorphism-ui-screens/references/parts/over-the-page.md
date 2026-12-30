# Over the page

## `showNeumorphicDialog`

Opens a dialog and waits for its answer.

`showNeumorphicDialog<T>(context, …)` gives `Future<T?>`: Shows a dialog over the page and completes with the value it is closed with.

- `BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool useRootNavigator = true`
- `String? closeLabel`

## `NeumorphicActionSheet`

What can be done to one thing, from the foot of a phone.

`NeumorphicActionSheet<T>(…)`

- `required List<NeumorphicActionSheetAction<T>> actions`: The actions, in order.
- `required ValueChanged<T> onSelected`: Called with the value of the chosen action.
- `Widget? title`: The title, such as what the actions are for.
- `Widget? message`: The text below the title.
- `VoidCallback? onCancel`: Called when Cancel is pressed; null shows no such button.
- `Widget? cancelLabel`: The label of that button; null says "Cancel" in the user's language.

## `NeumorphicSheet`

A panel at one side of the page.

`NeumorphicSheet(…)`

- `required Widget title`: The title, usually a `Text`.
- `required Widget child`: The content.
- `List<Widget> actions = const []`: The buttons at the bottom.
- `VoidCallback? onClose`: Called by the close button; null shows no close button.

## `NeumorphicContextMenu`

Commands on a right click or a long press.

`NeumorphicContextMenu(…)`

- `required List<RawMenuEntry> menuChildren`: The menu's items.
- `required Widget child`: The widget the menu is for.
- `String? semanticLabel`: The name for a screen reader.
- `String? regionLabel`: The name for a screen reader of a `child` that holds several things; null uses the text in it.
- `bool mergeSemantics = false`: Whether a screen reader gets `child` and its menu as one item.
- `MenuController? controller`: Opens the menu at a point of `child` with `open(position:)`, and closes it.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.

## Its pieces

`NeumorphicActionSheetAction<T>(value, …)`

- `T value`: The value that `showNeumorphicActionSheet` returns for it.
- `required Widget label`: The label.
- `Widget? icon`: An icon before the label.
- `bool destructive = false`: Whether it destroys something, such as deleting.
- `bool enabled = true`: Whether it can be chosen.
