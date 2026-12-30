# Over the page

## `showExpressiveDialog`

Opens a dialog and waits for its answer.

`showExpressiveDialog<T>(…)` gives `Future<T?>`: Shows the dialog that `builder` builds, and returns what it closes with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool useRootNavigator = true`

## `ExpressiveDialogAction`

One button of a dialog and the answer it gives.

`ExpressiveDialogAction(label, …)`

- `Widget label`: The label.
- `VoidCallback? onPressed`: Called when pressed, after the dialog has closed.
- `Object? value`: What the dialog returns.
- `bool closesDialog = true`: Whether it closes the dialog.
- `bool enabled = true`: Whether it can be pressed.
- `bool filled = false`: Whether it is a filled button, for the one action that matters most.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.
