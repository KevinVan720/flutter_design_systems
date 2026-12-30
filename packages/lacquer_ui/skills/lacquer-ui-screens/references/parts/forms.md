# Forms

## `LacquerField`

A name and a line of help round a control that has none of its own.

`LacquerField(…)`

- `required Widget child`: The control.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of the control, so that a press on the label gives it the focus.
- `bool? mergeSemantics`: Whether a screen reader reads the label, the control and the help text as one; when null, the control decides.

## `LacquerSwitchListTile`

A setting in one row with its switch.

`LacquerSwitchListTile(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? subtitle`: A second line below the title.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `EdgeInsetsGeometry? contentPadding`: The space around its content; when null, that of `style`, or else 8 above and below and 14 at the sides.

## `LacquerHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`LacquerHoldToConfirm(…)`

- `required String label`: The label, which says what holding does.
- `required RawConfirmCallback? onConfirm`: Called when the button is full; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `String? doneLabel`: The label when it is done; "Done" in the app's language when null.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
