# Rows and forms

## `SketchField`

Any control with its label over it and its help or error under it.

`SketchField(…)`

- `required Widget child`: The control.
- `String? labelText`: What the control is: drawn in the hand over it, and its name to a screen reader.
- `Widget? label`: What the control is, drawn over it in place of `labelText` (a `Text` takes the label hand); a screen reader hears `labelText`, else its text.
- `String? helperText`: Help under it.
- `Widget? helper`: Help under it, in place of `helperText`.
- `String? errorText`: What is wrong, under it; an empty string marks it wrong without text.
- `Widget? error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `bool required = false`: Whether an answer is required: said to a screen reader, and marked.
- `bool enabled = true`: Whether the control takes input: its label fades when not.
- `bool focused = false`: Whether the scribble stands under the label whatever the focus; the field draws it by itself while the control inside has the focus from a key.
- `FocusNode? focusNode`: The control's focus node, so a tap on the label focuses it.
- `bool? mergeSemantics`: Whether the control is one node that takes the label as its name.

## `SketchFieldset`

Controls that answer one question together, under one label.

`SketchFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The legend: what the controls answer.
- `String? helperText`: A note under the controls.
- `String? errorText`: What is wrong with the set, in the note's place, or null.
- `bool required = false`: Whether an answer is required: a mark after the legend, "required" spoken.
- `bool enabled = true`: Whether the controls take input.
- `Axis direction = Axis.vertical`: Down (the default) or along, wrapping.

## `SketchSwitchListTile`

A setting with its switch; the whole row turns it.

`SketchSwitchListTile(…)`

- `required Widget title`: What it turns on.
- `required bool value`: On or off.
- `required ValueChanged<bool>? onChanged`: Called with the next value; null turns it off.
- `Widget? subtitle`: A line under the title.
- `Widget? leading`: A glyph at its start.
- `SketchStyle? switchStyle`: Overrides for the switch at its end, over `SketchThemeData.switchStyle`, as `SketchSwitchIndicator.style` reads them.

## `SketchHoldToConfirm`

A key that is hatched full while it is held, for what can't be undone.

`SketchHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The glyph before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its line, its words and the strokes that fill it are danger red.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes the keyboard's focus when it is first shown.
