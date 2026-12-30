# Forms

## `LacquerField`

A name and a line of help round a control that has none of its own.

`LacquerField(…)`

- `required Widget child`: The control.
- `String? labelText`: What the control is.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: The label, any widget, in place of `labelText`; a screen reader hears its `Text`'s text.
- `Widget? helper`: Help under it, any widget, in place of `helperText`.
- `Widget? error`: What is wrong under it, any widget, in place of `errorText`.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The control's focus node, so a tap on the label focuses it.
- `bool? mergeSemantics`: Whether the control is one node named by the label.

## `LacquerSwitchListTile`

A setting in one row with its switch.

`LacquerSwitchListTile(…)`

- `required Widget title`: Its text, as Material's `SwitchListTile.title`: usually a `Text`, set in the body's typeface in the text colour.
- `Widget? subtitle`: A line under them, usually a `Text`, set in the secondary typeface; the row's name goes on with it.
- `required bool value`: On or off.
- `required ValueChanged<bool>? onChanged`: Called with the next value; null turns it off.
- `EdgeInsetsGeometry? contentPadding`: The space round its text and its switch, as Material's `SwitchListTile.contentPadding`; null, a list row's: 8 above and below, 14 at either end.

## `LacquerHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`LacquerHoldToConfirm(…)`

- `required String label`: The words on the plate: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The glyph before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its words are in the danger colour and oxblood fills it.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`
