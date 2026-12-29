# Over the page

## `showExpressiveDialog`

Opens a dialog and waits for its answer.

`showExpressiveDialog<T>(…)` gives `Future<T?>`: Raises the dialog `builder` builds (an `ExpressiveDialog`, usually) on the root navigator, centred over the scrim, fading in and out on the default effects spring.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool useRootNavigator = true`

## `ExpressiveDialogAction`

One button of a dialog and the answer it gives.

`ExpressiveDialogAction(label, …)`

- `Widget label`: The button's text.
- `VoidCallback? onPressed`: What a press does, after the dialog closes.
- `Object? value`: What the dialog's route returns when this action closes it.
- `bool closesDialog = true`: Whether a press closes the dialog.
- `bool enabled = true`: Whether the action can be pressed.
- `bool filled = false`: Whether the action is a filled button (Compose's `confirmButton = { Button(…) }`) rather than a text button: the dialog's one emphatic confirm, such as a destructive "Empty" or "Delete".
- `bool isDestructiveAction = false`: Whether the action loses something (Discard, Delete): a text action's text in the scheme's `error`, as a menu's destructive item sets them; a `filled` one filled in `error` under `onError`.
