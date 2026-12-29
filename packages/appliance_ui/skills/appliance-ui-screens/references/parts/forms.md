# Forms

## `ApplianceForm`

The fields of a form, checked together.

`ApplianceForm(…)`

- `required Widget child`: The fields, laid out as the page likes.
- `VoidCallback? onSubmitted`: Called by `submit` when every field is fine, after each field's `onSaved`.

## `ApplianceTextFormField`

A text field that is checked in a form.

`ApplianceTextFormField(…)`

- `TextEditingController? controller`: The text; null keeps its own, starting at `initialValue`.
- `String? initialValue`: The first words of a field with no `controller`.
- `FocusNode? focusNode`: Its focus, which a failed submit moves here when this field is the first that is wrong; null keeps its own.
- `FormFieldValidator<String>? validator`: Says what is wrong with the text, or null when they are fine.
- `FormFieldSetter<String>? onSaved`: Gets the text when the form submits and every field is fine.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onFieldSubmitted`: Called when the keyboard's action key submits the text.
- `AutovalidateMode autovalidateMode = AutovalidateMode.disabled`: When the field checks itself before a submit does; after a failed submit the form checks every field as it is edited, whatever this says.
- `String? labelText`: The text over the well.
- `String? hintText`: What the well says while it is empty: a format, never the label.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `String? helperText`: Help under the well; the error replaces it.
- `Widget? label`: The label as a widget, drawn over `labelText`: a `Text` keeps the label's lettering, any other widget is drawn as given.
- `Widget? hint`: The hint as a widget, drawn over `hintText` while the field is empty: a `Text` in the hint's print, any other widget as given.
- `Widget? helper`: The help as a widget, drawn over `helperText`: a `Text` in the help's print, any other widget as given.
- `Widget? leading`: A glyph at the well's start.
- `Widget? trailing`: What stands at the well's end (a unit).
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Whether the keyboard starts words or sentences in capitals.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `Iterable<String>? autofillHints`: What the platform may fill in.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every change.
- `bool enabled = true`: Whether the field takes words.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes focus when it first shows.
- `int? maxLines = 1`: The most lines; 1 centres one line in the well.
- `int? minLines`: The fewest lines the well shows.

## `ApplianceRadioGroup`

One of a few options, each with its words.

`ApplianceRadioGroup<T>(…)`

- `required List<T> options`: The choices, in order.
- `required T? value`: The one chosen; none when null.
- `required String Function(T) labelOf`: The text beside a choice's key, which a screen reader says too.
- `required ValueChanged<T>? onChanged`: Called with the choice the reader makes; null disables the group.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: What a choice's words are drawn as, in its `states` (an app's own widget: words in two weights, a price beside them); null: `labelOf`'s words in Appliance's body print.
- `bool Function(T)? isEnabled`: Whether a choice can be made; null: all can.
- `Widget? Function(T)? secondaryOf`: What shows after an option's words, as `RadioListTile.secondary` does (a palette's swatches); null, or null for an option, shows nothing.
- `Axis direction = Axis.vertical`: Which way the rows run, and which arrows move along them: a column by default.
- `String? semanticLabel`: What a screen reader calls the group.
- `FocusNode? focusNode`: The focus of the chosen option, or of the first enabled one while none is chosen, for a caller that moves focus to the group: a `RawFormField` round it, which a failed submit focuses; null keeps the options' own.
- `String? errorText`: What is wrong with the choice, under the group beside a red lamp, as a text field shows it; each radio says it is invalid.

## `ApplianceHoldToConfirm`

A key that has to be held, for a step that should not happen by accident.

`ApplianceHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: For what cannot be undone: the words and the lamps in the danger colour.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`
