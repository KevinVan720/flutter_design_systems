# Rows and forms

## `SpectrumForm`

Fields one under another, with one size and one place for their names.

`SpectrumForm(…)`

- `required List<Widget> children`: The fields, and anything between them.
- `SpectrumSize size = SpectrumSize.m`: The size of the fields.
- `SpectrumLabelPosition labelPosition = SpectrumLabelPosition.top`: Where the labels are.
- `double labelWidth = 120`: The width of the labels when they are before the fields.
- `bool emphasized = false`: Whether checkboxes, radio buttons and switches have the accent colour while they are on, instead of black.

## `SpectrumField`

Any control with its name over it and its help or error under it.

`SpectrumField(…)`

- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether it can be used.
- `SpectrumSize? size`: The size of the label and the texts; when null, that of its form, or medium without one.
- `FocusNode? focusNode`: The focus node of the control.
- `bool? mergeSemantics`: Whether a screen reader reads the label, the control and the help text as one; when null, the control decides.
- `required Widget child`: The control.

## `SpectrumDateField`

A day typed in a form.

`SpectrumDateField(…)`

- `required DateTime? value`: The date; null while it isn't complete.
- `required ValueChanged<DateTime?>? onChanged`: Called with the date when it is complete, and with null when a part of it is deleted; null disables it.
- `DateTime? firstDate`: The first date that can be entered.
- `DateTime? lastDate`: The last date that can be entered.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.

## `SpectrumHoldToConfirm`

A button that fills while it is held, for what can't be undone.

`SpectrumHoldToConfirm(…)`

- `required String label`: The label, which says what holding does.
- `required RawConfirmCallback? onConfirm`: Called when it was held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it must be held.
- `String? workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `String? doneLabel`: The label when it is done; "Done" in the app's language when null.
- `Widget? icon`: An icon before the label; null for none.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; when null, Flutter reports it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`SpectrumLabelPosition`: `top`, `side`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`
