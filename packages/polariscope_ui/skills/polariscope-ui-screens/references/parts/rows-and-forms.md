# Rows and forms

## `PolariscopeField`

Any control with its label over it and its help or error under it.

`PolariscopeField(…)`

- `required Widget child`: The control.
- `String? labelText`: What the control is: above it, and its name to a screen reader.
- `String? helperText`: Help below it, when there is no `errorText`.
- `String? errorText`: What is wrong, below it, with the error glyph.
- `bool required = false`: Whether an answer is required: marked with a star and said.
- `bool enabled = true`: Whether the control takes input: its label fades when not.
- `FocusNode? focusNode`: The control's focus node, so a tap on the label focuses it.
- `bool? mergeSemantics`: Whether the control is one node that takes the label as its name (see ui_core's `RawInputDecorator`).

## `PolariscopeDateField`

A day typed in a form.

`PolariscopeDateField(…)`

- `required DateTime? value`: The date.
- `required ValueChanged<DateTime?>? onChanged`: Called with each new date, or null when it is cleared; null disables it.
- `DateTime? firstDate`: The first date it takes.
- `DateTime? lastDate`: The last date it takes.
- `String? label`: The words over it.
- `String? helperText`: Help under it.
- `String? errorText`: An error under it.
- `String? semanticLabel`: What a screen reader calls it; `label` when null.

## `PolariscopeHoldToConfirm`

A key that is loaded further while it is held, for what can't be undone.

`PolariscopeHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its words are in the danger ink.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes focus when it appears.
