# Forms

## `GlossForm`

The fields of a form, checked together.

`GlossForm`

## `GlossTextFormField`

A field with its name, checked by its form.

`GlossTextFormField(…)`

- `TextEditingController? controller`: The text's controller, when the page keeps one; without it the field keeps its own, started at the initial value.
- `String? initialValue`
- `FocusNode? focusNode`
- `Widget? label`
- `Widget? hint`
- `Widget? helper`
- `Widget? error`
- `String? labelText`
- `String? hintText`
- `String? helperText`
- `Widget? prefixIcon`
- `Widget? suffix`
- `bool obscureText = false`
- `TextInputType? keyboardType`
- `TextInputAction? textInputAction`
- `TextCapitalization textCapitalization = TextCapitalization.none`
- `Iterable<String>? autofillHints`
- `List<TextInputFormatter>? inputFormatters`
- `bool readOnly = false`
- `bool autofocus = false`
- `int? maxLines = 1`
- `int? minLines`
- `ValueChanged<String>? onChanged`: Called as the text changes, and with the initial words when the form resets.
- `ValueChanged<String>? onFieldSubmitted`
- `FormFieldSetter<String>? onSaved`: An optional method to call with the final value when the form is saved via `FormState.save`.
- `FormFieldValidator<String>? validator`: An optional method that validates an input.
- `String? forceErrorText`: An optional property that forces the `FormFieldState` into an error state by directly setting the `FormFieldState.errorText` property without running the validator function.
- `bool enabled = true`: Whether the form is able to receive user input.
- `AutovalidateMode? autovalidateMode`

## `GlossHoldToConfirm`

A key that has to be held, for a step that should never happen by accident.

`GlossHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its words and the gel are ruby.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`
