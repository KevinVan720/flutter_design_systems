# Rows and forms

## `NeumorphicTextFormField`

A text field that is checked in a form.

`NeumorphicTextFormField(…)`

- `required String labelText`
- `TextEditingController? controller`: The text's controller, when the page keeps one; without it the field keeps its own, started at the initial value.
- `String? initialValue`
- `FocusNode? focusNode`
- `String? hintText`
- `String? helperText`
- `Widget? leading`
- `Widget? trailing`
- `TextInputType? keyboardType`
- `TextInputAction? textInputAction`
- `bool autofocus = false`
- `bool obscureText = false`
- `Iterable<String>? autofillHints`
- `List<TextInputFormatter>? inputFormatters`
- `int? maxLength`
- `int maxLines = 1`
- `ValueChanged<String>? onChanged`: Called as the text changes, and with the initial text when the form resets.
- `ValueChanged<String>? onFieldSubmitted`
- `VoidCallback? onEditingComplete`
- `FormFieldSetter<String>? onSaved`: An optional method to call with the final value when the form is saved via `FormState.save`.
- `FormFieldValidator<String>? validator`: An optional method that validates an input.
- `String? forceErrorText`: An optional property that forces the `FormFieldState` into an error state by directly setting the `FormFieldState.errorText` property without running the validator function.
- `bool enabled = true`: Whether the form is able to receive user input.
- `AutovalidateMode? autovalidateMode`

## `NeumorphicFormGroup`

Any control with its label over it and its help under it.

`NeumorphicFormGroup(…)`

- `required String labelText`: The text identifying this item or control.
- `String? helperText`: Supporting instructions below the group label.
- `required Widget child`: The content placed inside this component.

## `NeumorphicFieldset`

Controls that answer one question together.

`NeumorphicFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The legend: what the controls answer.
- `String? helperText`: Supporting text under the controls.
- `String? errorText`: What is wrong with the set, in the help's place, or null.
- `bool required = false`: Whether an answer is required: a mark after the legend, "required" spoken.
- `bool enabled = true`: Whether the controls take input.
- `Axis direction = Axis.vertical`: Down (the default) or along, wrapping.

## `NeumorphicSwitchRow`

A setting with its switch.

`NeumorphicSwitchRow(…)`

- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `required Widget label`: The text identifying this item or control.
- `Widget? subtitle`: Supporting text displayed with the primary content.
- `required bool value`: Whether the switch is on.
- `ValueChanged<bool>? onChanged`: Reports a user-requested value change; update the supplied value to reflect it.
- `FocusNode? focusNode`: Focus for the whole switch row.
- `Widget? leading`: A decorative mark inside the row's single activation target.

`NeumorphicSwitchRow.check(…)`: The switch row with the checkbox's box in the switch's place: its words in the title type, the box on the row's end edge where a switch stands, and the whole row one target heard as one checkbox.

## `NeumorphicDateField`

A day in a form.

`NeumorphicDateField(…)`

- `required String labelText`: The text over the groove, the field's spoken name and the calendar's title.
- `required DateTime? value`: The day shown; null shows the `hintText`.
- `required ValueChanged<DateTime>? onChanged`: Hands over the day chosen in the calendar.
- `DateTime? firstDate`: The first day the calendar offers; null leaves it open.
- `DateTime? lastDate`: The last day the calendar offers; null leaves it open.
- `String? hintText`: What the groove says before a day is chosen ("Choose a date", by default).
- `String? helperText`: Help under the groove.
- `String? errorText`: A failure under the groove, with the look's error mark at its end.
- `FocusNode? focusNode`: An optional focus node for the field; it uses its own when null.
- `bool autofocus = false`: Whether the field takes focus when it first appears.

## `NeumorphicChoices`

One of a few options as tiles.

`NeumorphicChoices(…)`

- `required List<NeumorphicChoice> options`: The available choices, in display order.
- `String? value`: The value of the value option; none, if null.
- `ValueChanged<String>? onChanged`: Reports a user-requested value change; update the supplied value to reflect it.

## `NeumorphicList`

Rows with a crease between them, on a slab or a card.

`NeumorphicList(…)`

- `required List<Widget> children`: The content widgets, in reading order.

## `NeumorphicKvRow`

A label and its value on one line.

`NeumorphicKvRow(…)`

- `required Widget label`: The text identifying this item or control.
- `required Widget value`: The formatted value paired with the label.
- `bool isFirst = false`: No rule above, whatever its list says.
- `bool live = false`: The value is live: pigment text.

## `NeumorphicTotalRow`

A list's last line: what it adds up to.

`NeumorphicTotalRow(…)`

- `required Widget label`: The text identifying this item or control.
- `required Widget value`: The formatted total paired with the label.

## `NeumorphicTodoRow`

A thing to do: a round check and its text.

`NeumorphicTodoRow(…)`

- `required Widget title`: The primary heading.
- `Widget? note`: Supporting text displayed with the primary content.
- `bool value = false`: Whether the task is complete.
- `bool live = false`: Whether to emphasize the active state with the pigment colour.
- `ValueChanged<bool>? onChanged`: Reports a user-requested value change; update the supplied value to reflect it.
- `bool isFirst = false`: No rule above, whatever its list says.

## `NeumorphicStepRow`

One timed step of a list.

`NeumorphicStepRow(…)`

- `required Widget time`: The displayed time of this step.
- `required Widget title`: The primary heading.
- `Widget? value`: An optional formatted value at the end of the row.
- `NeumorphicStepStatus state = NeumorphicStepStatus.past`: Whether this step is past, current or upcoming.
- `bool isFirst = false`: No rule above, whatever its list says.

## `NeumorphicHoldToConfirm`

A key that goes in and fills while it is held, for what can't be undone.

`NeumorphicHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The glyph before the words; null: none, or a warning where it deletes something.
- `bool isDestructiveAction = false`: Whether it deletes something: its glyph and words are in the danger text colour, and so is what fills the key.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: An optional externally owned focus node.
- `bool autofocus = false`: Whether it takes focus when it first appears.

## Its pieces

`NeumorphicChoice(…)`

- `required Widget label`: The text identifying this item or control.
- `Widget? note`: Supporting text displayed with the primary content.
- `String? value`: The stable value returned when this choice is selected.

`NeumorphicStepStatus`: `past`, `live`, `next`
