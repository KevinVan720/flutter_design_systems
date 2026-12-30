# Rows and forms

## `WeField`

Any control with its name over it and its help or error under it.

`WeField(…)`

- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of the control.
- `bool? mergeSemantics`: Whether a screen reader reads the label, the control and the help text as one; when null, the control decides.
- `required Widget child`: The control.

## `WeDateField`

A day typed in a form.

`WeDateField(…)`

- `required DateTime? value`: The date; null while it isn't complete.
- `required ValueChanged<DateTime?>? onChanged`: Called with the date when it is complete, and with null when a part of it is deleted; null disables it.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.

## `WeHoldToConfirm`

A button that fills while it is held, for what can't be undone.

`WeHoldToConfirm(…)`

- `required String label`: The label, which says what holding does.
- `required RawConfirmCallback? onConfirm`: Called when it was held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it must be held.
- `String? workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `String? doneLabel`: The label when it is done; "Done" in the app's language when null.
- `Widget? icon`: An icon before the label; null for none.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; when null, Flutter reports it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
