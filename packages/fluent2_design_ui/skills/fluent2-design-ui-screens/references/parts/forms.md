# Forms

## `Fluent2Form`

The fields of a form, checked together.

`Fluent2Form(…)`

- `required Widget child`: The fields, laid out as the screen likes.
- `VoidCallback? onSubmitted`: Called by `submit` when every field is fine, after each field's `onSaved`.

## `Fluent2TextFormField`

A field with its name, checked by its form.

`Fluent2TextFormField(…)`

- `TextEditingController? controller`: The text; null keeps its own, starting at `initialValue`.
- `String? initialValue`: The first text of a field with no `controller`.
- `FocusNode? focusNode`: Its focus, which a failed submit moves here when this field is the first that is wrong; null keeps its own.
- `FormFieldValidator<String>? validator`: Says what is wrong with the text, or null when it is fine.
- `FormFieldSetter<String>? onSaved`: Gets the text when the form submits and every field is fine.
- `ValueChanged<String>? onChanged`: Reports each edit.
- `ValueChanged<String>? onFieldSubmitted`: Reports the text when the keyboard's action is pressed.
- `AutovalidateMode autovalidateMode = AutovalidateMode.disabled`: When the field checks itself before a submit does; after a failed submit the form checks every field as it is edited whatever this says.
- `String? labelText`: What it holds, over the box.
- `Widget? label`: `labelText` as a widget of the app's own (`Fluent2FormField.label`).
- `String? hintText`: What an empty field says.
- `Widget? hint`: `hintText` as a widget of the app's own (`Fluent2TextField.hint`).
- `String? helperText`: A quiet line under the field.
- `Widget? helper`: `helperText` as a widget of the app's own (`Fluent2FormField.helper`).
- `bool required = false`: Whether it must be filled: the asterisk and "required" said after the name.
- `Widget? prefixIcon`: A glyph at the field's start.
- `bool password = false`: Whether it hides what is typed, with a button that shows it.
- `bool readOnly = false`: Whether the text can be selected and copied but not changed.
- `bool autofocus = false`: Whether it takes focus when it first shows.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The action the keyboard's enter key names.
- `List<TextInputFormatter>? inputFormatters`: What the field lets through as it is typed.
- `Fluent2InputSize size = Fluent2InputSize.medium`: Its height: small 24, medium 32, large 40.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How its box is drawn.

## `Fluent2FormSection`

A titled group of fields.

`Fluent2FormSection(…)`

- `required List<Widget> children`: The section's fields, in order.
- `Widget? title`: The section's heading; null shows none.
- `Widget? description`: A line under the heading; null shows none.
- `Widget? footnote`: A quiet line under the fields; null shows none.

## `Fluent2HoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`Fluent2HoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its words, and what fills it, are in the danger colour.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`
