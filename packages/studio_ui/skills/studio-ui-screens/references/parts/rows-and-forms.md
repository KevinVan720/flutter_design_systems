# Rows and forms

## `StudioForm`

The fields of a form, checked together.

`StudioForm(…)`

- `required Widget child`: The fields, laid out as the screen likes.
- `VoidCallback? onSubmit`: Called by `submit` when every field is fine, after each field's `onSaved`.

## `StudioTextFormField`

A text field that takes part in a form.

`StudioTextFormField(…)`

- `TextEditingController? controller`: The text; null keeps its own, starting at `initialValue`.
- `String? initialValue`: The first text of a field with no `controller`.
- `FocusNode? focusNode`: Its focus, which a failed submit moves here when this field is the first that is wrong; null keeps its own.
- `FormFieldValidator<String>? validator`: Says what is wrong with the text, or null when it is fine.
- `FormFieldSetter<String>? onSaved`: Gets the text when the form submits and every field is fine.
- `ValueChanged<String>? onChanged`: Reports each edit.
- `ValueChanged<String>? onFieldSubmitted`: Reports the text when the keyboard's action is pressed.
- `AutovalidateMode autovalidateMode = AutovalidateMode.disabled`: When the field checks itself before a submit does; after a failed submit the form checks every field as it is edited whatever this says.
- `String? labelText`: What it holds, printed above the window.
- `String? hintText`: What an empty field says.
- `String? helperText`: A quiet line under the field.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `Widget? helper`: The note under it as a widget, in `helperText`'s place (the widget wins).
- `Widget? prefixIcon`: A glyph at the window's start.
- `bool enabled = true`: Whether it takes text; off, it dims.
- `bool readOnly = false`: Whether the text can be selected and copied but not changed.
- `bool autofocus = false`: Whether it takes focus when it first shows.
- `bool obscureText = false`: Whether it hides what is typed.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The action the keyboard's enter key names.
- `TextCapitalization textCapitalization = TextCapitalization.sentences`: Which letters the keyboard capitalises.
- `List<TextInputFormatter>? inputFormatters`: What the field lets through as it is typed.
- `Iterable<String>? autofillHints`: What an autofill service may offer it.
- `int? maxLines = 1`: The most lines it grows to.
- `int? minLines`: The fewest lines it stands.

## `StudioFieldset`

Controls that answer one question, under one label.

`StudioFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The legend: what the controls answer.
- `String? helperText`: A note under the controls.
- `String? errorText`: What is wrong with the set, in the note's place, or null.
- `bool required = false`: Whether an answer is required (a screen reader says so).
- `bool enabled = true`: Whether the controls are on.
- `Axis direction = Axis.vertical`: Down (the default) or along, wrapping.

## `StudioCheckRow`

A box to tick with its words.

`StudioCheckRow(…)`

- `required Widget label`: What it checks.
- `Widget? note`: A line under `label`; none when null.
- `required bool value`: Whether it is checked.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `bool isError = false`: Whether what it answers is wrong.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `bool mixed = false`: Whether the key shows mixed instead of `value`, as `StudioCheckbox.mixed`.

## `StudioHoldToConfirm`

A key that sinks as it is held, for what can't be undone.

`StudioHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its words and its lamps are in the danger colour.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`
