# Rows and forms

## `TermFieldset`

Controls that answer one question, under one label.

`TermFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The legend: what the controls answer.
- `String? helperText`: A note under the controls.
- `String? errorText`: What is wrong with the set, in the note's place, or null.
- `bool required = false`: Whether an answer is required: a `*` after the legend, and a screen reader says so.
- `bool enabled = true`: Whether the controls are on.
- `Axis direction = Axis.vertical`: Down (the default) or along the line, a cell apart, wrapping.

## `TermTimeField`

A time typed in its parts.

`TermTimeField(…)`

- `required TermTime? value`: The time, or null.
- `required ValueChanged<TermTime>? onChanged`: Called with each valid time typed or stepped; null disables it.
- `String? labelText`: What the time is.
- `String? helperText = _timeHelp`: Help under the frame; by default the times it takes and, where keys are shown (`termKeysShown`), the keys that step it, `00:00–23:59 · ↑↓`, in the reader's digits.
- `Widget? label`: The label as a widget, in place of `labelText`'s text (see `TermTextField.label`).
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `int step = 15`: How many minutes an arrow steps it.
- `String? errorText`: What is wrong with the time, in the frame's bottom line after a `✗`, as `TermTextField.errorText`.

## `TermHoldToConfirm`

A button that fills cell by cell while it is held, for what can't be undone.

`TermHoldToConfirm(…)`

- `required String label`: The words in the brackets: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "working".
- `String? doneLabel`: The words once it is done; null: "done".
- `Widget? icon`: The glyph before the words; null: none, or the danger's `✗`.
- `bool isDestructiveAction = false`: Whether it deletes something: in the danger colour, `✗` before the words.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`TermTime(…)`

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.
