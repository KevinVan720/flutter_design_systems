# Over the page

## `LedgerDialog`

A question on a slip in the middle, shown by LedgerDialog.show.

`LedgerDialog(…)`

- `required Widget title`: The decision, in the serif.
- `Widget? body`: The question's text.
- `List<Widget> children = const []`: Parts after the body.
- `LedgerDialogType type = LedgerDialogType.confirm`: What it asks: its two actions and the confirm's colour.
- `Widget? confirmLabel`: The confirming action's text; null is "Confirm" ("Got it" to acknowledge, "Delete" to destroy).
- `Widget? cancelLabel`: The text of the action that dismisses it; null is the shared text's Cancel (`RawWidgetsLocalizations.cancelButtonLabel`).
- `VoidCallback? onConfirmPressed`: What the confirming action does; null disables it.
- `VoidCallback? onCancelPressed`: What Cancel does; null leaves it to the route's pop.
- `List<LedgerDialogAction>? actions`: Its actions, in reading order with the confirm last, in place of the two that `type` picks: they share the width evenly, or stack across it, the last on top, when one's text would not fit its share.

`LedgerDialog.show(context, …)` gives `Future<bool?>`: Raises a `LedgerDialog` over the whole app (the app's root navigator, `LedgerHost.navigatorOf`) on ui_core's `RawModalDialogRoute`.

- `BuildContext context`
- `required String title`
- `String? body`
- `List<Widget> children = const []`
- `LedgerDialogType type = LedgerDialogType.confirm`
- `String? confirmLabel`
- `String? cancelLabel`

`LedgerDialog.showActions<T>(context, …)` gives `Future<T?>`: Raises a `LedgerDialog` with `actions` as `show` raises one.

- `BuildContext context`
- `required String title`
- `required List<LedgerDialogAction> actions`
- `String? body`
- `List<Widget> children = const []`

## Its pieces

`LedgerDialogAction(label, …)`

- `String label`: The action's text.
- `VoidCallback? onPressed`: What a press does; null draws it out of use in a dialog standing in a page.
- `Object? value`: What `LedgerDialog.showActions` completes with when this action closes it.
- `bool isDefaultAction = false`: Whether it is the action the dialog is for (Save, Send), in the green.
- `bool isDestructiveAction = false`: Whether it cannot be taken back (Discard, Delete), in the vermilion; the dialog opens with the focus on an action that is not.

`LedgerDialogType`: `confirm`, `destructive`, `acknowledge`
