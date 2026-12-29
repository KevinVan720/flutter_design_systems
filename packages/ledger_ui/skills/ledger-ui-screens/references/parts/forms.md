# Forms

## `LedgerField`

A name and a line of help round a control that has none of its own.

`LedgerField(…)`

- `required String labelText`: The field's name, in the small capitals over it.
- `TextEditingController? controller`: The text typed; the field makes its own when none is given, and never disposes one it was given.
- `String? hintText`: The text shown while it is empty.
- `String? prefix`: Text in the serif before the typed ones (`$`).
- `Widget? note`: A line under the field.
- `ValueChanged<String>? onChanged`: Called with the text as they are typed.
- `TextInputType? keyboardType`: The keyboard the field asks for.
- `FocusNode? focusNode`
- `Widget? child`: A control in the typed line's place; it speaks for itself.
- `String? value`: Text shown read only on the typed line, read as the field's value.
- `bool autofocus = false`
- `String? errorText`: What is wrong, under the field in the danger ink in the `note`'s place, as a text field writes its error: the rule turns to the danger red, a `child` control shows its own error state, and a screen reader hears the field as invalid, the error as its hint.

## `LedgerHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`LedgerHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its words, and what fills it, are in the danger colour.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`
