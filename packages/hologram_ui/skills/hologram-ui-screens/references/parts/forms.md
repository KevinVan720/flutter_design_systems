# Forms

## `HologramHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`HologramHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its light speaks in danger.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
