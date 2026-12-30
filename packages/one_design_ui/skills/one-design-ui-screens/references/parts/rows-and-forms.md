# Rows and forms

## `OneTile`

A small coloured circle with a white icon, for a row that opens a page of settings.

`OneTile(…)`

- `required Widget icon`: The icon.
- `Color? color`: The colour of the circle; null takes the accent colour.
- `double size = 27`: Its width.
- `String? semanticLabel`: The name for a screen reader, if there is no text beside it.

## `OneField`

A label, a help text and an error for any control.

`OneField(…)`

- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of the control.
- `bool? mergeSemantics`: Whether a screen reader reads the label, the control and the help text as one; null lets the control decide.
- `required Widget child`: The control.

## `OneDateField`

A field for typing a day.

`OneDateField(…)`

- `required DateTime? value`: The date; null while it isn't complete.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new date, or with null while it isn't complete; null disables it.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.

## `OneHoldToConfirm`

A button that is held, for what can't be undone.

`OneHoldToConfirm(…)`

- `required String label`: The label, for what holding does.
- `required RawConfirmCallback? onConfirm`: Called after `duration`; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it must be held.
- `String? workingLabel`: The label while `onConfirm` is running; null is "Working".
- `String? doneLabel`: The label when it is done; null is "Done".
- `Widget? icon`: The icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `RawConfirmErrorCallback? onError`: Called with the error if `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
