# Forms

## `KeycapSwitchListTile`

A setting in one row with its switch.

`KeycapSwitchListTile(…)`

- `required Widget title`: The row's text: the switch's name.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null turns the row off.
- `Widget? subtitle`: A supporting line.
- `Widget? leading`: A glyph at its start.
- `int maxSubtitleLines = 1`: How many lines the `subtitle` may take.

## `KeycapHoldToConfirm`

A key that has to be held, for a step that should never happen by accident.

`KeycapHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: For what cannot be undone: the words and the light in the danger colour.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`
