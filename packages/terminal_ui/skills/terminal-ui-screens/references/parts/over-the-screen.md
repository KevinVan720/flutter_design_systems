# Over the screen

## `showTermConfirmDialog`

Asks a y/N question and waits for the answer.

`showTermConfirmDialog(…)` gives `Future<bool?>`: Asks `message` as a y/N question and completes with true for yes, false for no and null when dismissed.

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

`showTermDialog<T>(…)` gives `Future<T?>`: Raises the dialog `builder` makes over the app, the screen behind dimmed, and completes with what it pops.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool isAlert = false`
- `String? semanticLabel`
- `bool useRootNavigator = true`

## `showTermSheet`

Opens a sheet at the foot.

`showTermSheet<T>(…)` gives `Future<T?>`: Raises the sheet `builder` makes at the foot of the screen, or in the middle of a window `dialogFrom` wide (null: at the foot of every window), the screen behind dimmed, and completes with what it pops.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool isAlert = false`
- `String? semanticLabel`
- `bool useRootNavigator = true`
- `double? dialogFrom = 600`

## `showTermActionSheet`

A short list of commands on one thing.

`showTermActionSheet<T>(…)` gives `Future<T?>`: A list of actions at the screen's foot, and in the middle of a window `dialogFrom` wide: `title` cut into the top line, `message` dim under it, a row per action (lit under the keyboard or a pointer, the destructive in red) and `cancel` last.

- `required BuildContext context`
- `required List<TermSheetAction<T>> actions`
- `Widget? title`
- `Widget? message`
- `String? cancelLabel`
- `double? dialogFrom = 600`

## `TermContextMenu`

Commands on a right click or a long press.

`TermContextMenu(…)`

- `required List<RawMenuEntry> menuChildren`: The menu's rows.
- `required Widget child`: The region it opens over.
- `String? semanticLabel`: What a screen reader calls the menu.
- `String? regionLabel`: What a screen reader calls the region the menu opens over, for a `child` of several parts each heard inside it; null: the words of the parts in it.
- `bool mergeSemantics = false`: Whether `child` and the menu's "Show menu" are heard as one node, the child's words and actions with the menu's: for a child that is one thing (a message, a file's tile).

## Its pieces

`TermSheetAction<T>(…)`

- `required Widget label`: Its text.
- `required T value`: What the sheet completes with.
- `bool isDestructiveAction = false`: Whether it destroys something: in the danger colour.
