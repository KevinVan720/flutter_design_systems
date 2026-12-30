# Rows and forms

## `PixelField`

Any control with its label over it and its help or error under it.

`PixelField(…)`

- `required Widget child`: The control.
- `String? labelText`: What the control is: over it, and its name to a screen reader.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, under it; an empty string marks it wrong without words.
- `bool required = false`: Whether an answer is required: marked with a star and said.
- `bool enabled = true`: Whether the control takes input: its label fades when not.
- `FocusNode? focusNode`: The control's focus node, so a tap on the label focuses it.
- `bool? mergeSemantics`: Whether the control is one node that takes the label as its name.

## `PixelHoldToConfirm`

A key that fills while it is held, for what can't be undone.

`PixelHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The glyph before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its words are in the danger colour, and it fills with that colour.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
