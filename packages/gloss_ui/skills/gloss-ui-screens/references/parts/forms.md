# Forms

## `GlossForm`

The fields of a form, checked together.

`GlossForm`

## `GlossTextFormField`

A field with a label, checked by its form.

`GlossTextFormField(…)`

- `TextEditingController? controller`: The text; null creates a controller that starts with `initialValue`.
- `String? initialValue`: An optional value to initialize the form field to, or null otherwise.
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
- `ValueChanged<String>? onChanged`: Called when the text changes, also when the form resets.
- `ValueChanged<String>? onFieldSubmitted`
- `FormFieldSetter<String>? onSaved`: An optional method to call with the final value when the form is saved via `FormState.save`.
- `FormFieldValidator<String>? validator`: An optional method that validates an input.
- `String? forceErrorText`: An optional property that forces the `FormFieldState` into an error state by directly setting the `FormFieldState.errorText` property without running the validator function.
- `bool enabled = true`: Whether the form is able to receive user input.
- `AutovalidateMode? autovalidateMode`: Used to enable/disable this form field auto validation and update its error text.

## `GlossHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`GlossHoldToConfirm(…)`

- `required String label`: The label, saying what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null disables the button.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The label while `onConfirm`'s Future runs; "Working" when null.
- `String? doneLabel`: The label when it is done; "Done" when null.
- `Widget? icon`: The icon before the label.
- `bool isDestructiveAction = false`: Whether it destroys something, which makes it red.
- `RawConfirmErrorCallback? onError`: Called with what `onConfirm` failed with; when null, Flutter reports the error.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
