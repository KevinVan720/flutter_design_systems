# Rows and forms

## `PixelField`

Any control with its label over it and its help or error under it.

`PixelField(…)`

- `required Widget child`: The control.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether the label and texts look enabled.
- `FocusNode? focusNode`: The focus node of the control, so that a press on the label gives it the focus.
- `bool? mergeSemantics`: Whether a screen reader reads the label and the control as one.

## `PixelHoldToConfirm`

A key that fills while it is held, for what can't be undone.

`PixelHoldToConfirm(…)`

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
