# Forms

## `CyberdeckSwitchListTile`

A setting in one row with its switch.

`CyberdeckSwitchListTile(…)`

- `required Widget title`: The row's words, usually a `Text`: the switch's name.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null turns the row off.
- `Widget? subtitle`: A supporting line under `title`, usually a `Text`, in the secondary surface.
- `Widget? leading`: A glyph at its start.
- `EdgeInsetsGeometry? contentPadding`: The row's padding.

## `CyberdeckCheckboxListTile`

A yes or no in one row with its box.

`CyberdeckCheckboxListTile(…)`

- `required Widget title`: The row's words, usually a `Text`: the checkbox's name.
- `required bool value`: Whether it is checked.
- `required ValueChanged<bool?>? onChanged`: Called with the new value; null turns the row off.
- `Widget? subtitle`: A supporting line under `title`, usually a `Text`, in the secondary surface.
- `Widget? leading`: A glyph at its start.
- `EdgeInsetsGeometry? contentPadding`: The row's padding.

## `CyberdeckHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`CyberdeckHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: For what cannot be undone: the words, the line and the segments in the danger colour.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`
