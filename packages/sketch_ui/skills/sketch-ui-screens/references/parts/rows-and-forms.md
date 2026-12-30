# Rows and forms

## `SketchField`

Any control with its label over it and its help or error under it.

`SketchField(…)`

- `required Widget child`: The control.
- `String? labelText`: The label above it, which is also the name for a screen reader.
- `Widget? label`: A widget in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `bool required = false`: Whether an answer is required: the label gets a star, and a screen reader says so.
- `bool enabled = true`: Whether the control can be used.
- `bool focused = false`: Whether the label always has the line for the focus.
- `FocusNode? focusNode`: The focus node of the control, so that a tap on the label focuses it.
- `bool? mergeSemantics`: Whether a screen reader reads the label and the control as one.

## `SketchFieldset`

Controls that answer one question together, under one label.

`SketchFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether an answer is needed.
- `bool enabled = true`: Whether it can be used.
- `Axis direction = Axis.vertical`: Whether the controls are in a column or in a row that wraps.

## `SketchSwitchListTile`

A setting with its switch; the whole row turns it.

`SketchSwitchListTile(…)`

- `required Widget title`: The title, usually a `Text`.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: An icon at the start.
- `SketchStyle? switchStyle`: The style of the switch; it overrides `SketchThemeData.switchStyle`.

## `SketchHoldToConfirm`

A key that is hatched full while it is held, for what can't be undone.

`SketchHoldToConfirm(…)`

- `required String label`: The text on the button, which says what it does.
- `required RawConfirmCallback? onConfirm`: Called when it has been held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The text while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `String? doneLabel`: The text when it is done; null says "Done" in the user's language.
- `Widget? icon`: An icon before the text; null shows none.
- `bool isDestructiveAction = false`: Whether it destroys something.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
