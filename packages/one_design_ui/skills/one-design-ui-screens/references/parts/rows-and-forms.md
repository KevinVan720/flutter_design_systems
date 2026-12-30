# Rows and forms

## `OneTile`

A small disc in a colour with a white icon, before a row that opens settings.

`OneTile(…)`

- `required Widget icon`: The icon.
- `Color? color`: The disc's colour; the accent when null.
- `double size = 27`: How wide it is.
- `String? semanticLabel`: What a screen reader calls it, where no words stand beside it.

## `OneField`

Any control with its name over it and its help or error under it.

`OneField(…)`

- `String? labelText`: Its name.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, in place of `helperText`; an empty string marks the control without words.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The control's focus: a tap on the name gives it.
- `bool? mergeSemantics`: Whether the name, the control and the help are read as one; decided by the control when null.
- `required Widget child`: The control.

## `OneDateField`

A day typed in a form.

`OneDateField(…)`

- `required DateTime? value`: The day; null while the field is not filled.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day once it is whole, or null when a part is taken away; null turns the field off.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one.

## `OneHoldToConfirm`

A button that fills while it is held, for what can't be undone.

`OneHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called at the end of `duration`; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: An icon before the words.
- `bool isDestructiveAction = false`: Whether it destroys something: it is red.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
