# Over the page

## `showTermConfirmDialog`

Asks a yes or no question and waits for the answer.

`showTermConfirmDialog(…)` gives `Future<bool?>`: Asks a question with yes and no.

- `required BuildContext context`
- `required Widget title`
- `required Widget message`
- `required String confirmLabel`
- `String? cancelLabel`
- `bool isDestructiveAction = false`
- `String? typedConfirmation`
- `bool? sheet`

## `showTermDialog`

Opens a dialog of your own.

`showTermDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool isAlert = false`
- `String? semanticLabel`
- `bool useRootNavigator = true`

## `showTermSheet`

Opens a sheet at the bottom.

`showTermSheet<T>(…)` gives `Future<T?>`: Opens the sheet of `builder`.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool isAlert = false`
- `String? semanticLabel`
- `bool useRootNavigator = true`
- `double? dialogFrom = 600`

## `showTermActionSheet`

A few actions for one thing.

`showTermActionSheet<T>(…)` gives `Future<T?>`: Shows a few actions at the bottom of the screen.

- `required BuildContext context`
- `required List<TermSheetAction<T>> actions`
- `Widget? title`
- `Widget? message`
- `String? cancelLabel`
- `double? dialogFrom = 600`

## `TermContextMenu`

A menu on a right click or a long press.

`TermContextMenu(…)`

- `required List<RawMenuEntry> menuChildren`: The entries.
- `required Widget child`: What it opens on.
- `String? semanticLabel`: The name of the menu for a screen reader.
- `String? regionLabel`: The name of `child` for a screen reader, if it has several texts; null reads them.
- `bool mergeSemantics = false`: Whether a screen reader reads `child` as one thing, with the menu as its action.

## Its pieces

`TermSheetAction<T>(…)`

- `required Widget label`: Its label.
- `required T value`: The result when it is chosen.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
