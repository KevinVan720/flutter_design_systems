# Rows and forms

## `SpectrumForm`

Fields one under another, with one size and one place for their names.

`SpectrumForm(…)`

- `required List<Widget> children`: The fields, and what stands between them.
- `SpectrumSize size = SpectrumSize.m`: How large they are.
- `SpectrumLabelPosition labelPosition = SpectrumLabelPosition.top`: Where their names stand.
- `double labelWidth = 120`: How wide the names are where they stand beside their fields.
- `bool emphasized = false`: Whether check boxes, radios and switches that are on are in the accent.

## `SpectrumField`

Any control with its name over it and its help or error under it.

`SpectrumField(…)`

- `String? labelText`: Its name.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, in place of `helperText`; an empty string marks the control without words.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `SpectrumSize? size`: How large its words are; its form's size when null.
- `FocusNode? focusNode`: The control's focus: a tap on the name gives it.
- `bool? mergeSemantics`: Whether the name, the control and the help are read as one; decided by the control when null.
- `required Widget child`: The control.

## `SpectrumDateField`

A day typed in a form.

`SpectrumDateField(…)`

- `required DateTime? value`: The day; null while the field is not filled.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day once it is whole, or null when a part is taken away; null turns the field off.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `SpectrumSize? size`: How large it is; its form's size when null, and medium outside one.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one.

## `SpectrumHoldToConfirm`

A button that fills while it is held, for what can't be undone.

`SpectrumHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called at the end of `duration`; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: An icon before the words.
- `bool isDestructiveAction = false`: Whether it destroys something: red words, and red behind them.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`SpectrumLabelPosition`: `top`, `side`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`
