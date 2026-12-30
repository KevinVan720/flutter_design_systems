# Forms

## `CyberdeckSwitchListTile`

A switch with its label.

`CyberdeckSwitchListTile(…)`

- `required Widget title`: The label.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? subtitle`: The second line.
- `Widget? leading`: The icon before the label.
- `EdgeInsetsGeometry? contentPadding`: The space around it.

## `CyberdeckCheckboxListTile`

A checkbox with its label.

`CyberdeckCheckboxListTile(…)`

- `required Widget title`: The label.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool?>? onChanged`: Called with the new value; null disables it.
- `Widget? subtitle`: The second line.
- `Widget? leading`: The icon before the label.
- `EdgeInsetsGeometry? contentPadding`: The space around it.

## `CyberdeckHoldToConfirm`

A button that is held, for a step that must not happen by accident.

`CyberdeckHoldToConfirm(…)`

- `required String label`: The label, for what holding does.
- `required RawConfirmCallback? onConfirm`: Called after `duration`; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it must be held.
- `String? workingLabel`: The label while `onConfirm` is running; null is "Working".
- `String? doneLabel`: The label when it is done; null is "Done".
- `Widget? icon`: The icon before the label; null for none.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `RawConfirmErrorCallback? onError`: Called with the error if `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
