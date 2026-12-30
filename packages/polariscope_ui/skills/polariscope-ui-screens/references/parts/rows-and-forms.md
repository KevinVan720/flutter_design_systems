# Rows and forms

## `PolariscopeField`

Any control with its label over it and its help or error under it.

`PolariscopeField(…)`

- `required Widget child`: The control.
- `String? labelText`: The label above it, which is also its name for a screen reader.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether the label and texts look enabled.
- `FocusNode? focusNode`: The focus node of the control.
- `bool? mergeSemantics`: Whether a screen reader reads the label and the control as one.

## `PolariscopeDateField`

A day typed in a form.

`PolariscopeDateField(…)`

- `required DateTime? value`: The date.
- `required ValueChanged<DateTime?>? onChanged`: Called with the date when it is complete, and with null when it no longer is; null disables it.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `String? label`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## `PolariscopeHoldToConfirm`

A key that is loaded further while it is held, for what can't be undone.

`PolariscopeHoldToConfirm(…)`

- `required String label`: The label, which says what holding does.
- `required RawConfirmCallback? onConfirm`: Called when the button is full; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `String? doneLabel`: The label when it is done; "Done" in the app's language when null.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
