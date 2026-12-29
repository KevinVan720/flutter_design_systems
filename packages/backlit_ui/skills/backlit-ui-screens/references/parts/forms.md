# Forms

## `BacklitField`

A name and a line of help round a control that has none of its own.

`BacklitField(…)`

- `String? labelText`: Its name.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`; an empty string marks the control without words.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The control's focus: a tap on the name gives it.
- `bool? mergeSemantics`: Whether the name, the control and the help are read as one; decided by the control when null.
- `required Widget child`: The control.

## `BacklitDateField`

A day that is typed.

`BacklitDateField(…)`

- `required DateTime? value`: The day; null while the field is not filled.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day once it is whole, or null when a part is taken away; null turns the field off.
- `DateTime? firstDate`: The first day it takes.
- `DateTime? lastDate`: The last day it takes.
- `String? labelText`: Its name, over it.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one.

## `BacklitHoldToConfirm`

A button that has to be held, for a step that should not happen by accident.

`BacklitHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called at the end of `duration`; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: An icon before the words.
- `bool isDestructiveAction = false`: Whether it destroys something: red words, and a red light.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: Its focus; its own when null.
- `bool autofocus = false`: Whether it takes the focus when the page opens.
