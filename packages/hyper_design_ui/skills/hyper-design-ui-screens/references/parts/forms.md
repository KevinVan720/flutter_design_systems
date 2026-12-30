# Forms

## `HyperField`

A name and a line of help round a control that has none of its own.

`HyperField(…)`

- `String? labelText`: Its name.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, in place of `helperText`; an empty string marks the control without words.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The control's focus: a tap on the name gives it.
- `bool? mergeSemantics`: Whether the name, the control and the help are read as one; decided by the control when null.
- `required Widget child`: The control.

## `HyperHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`HyperHoldToConfirm(…)`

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
