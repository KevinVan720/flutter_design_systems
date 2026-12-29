# Rows and forms

## `MinimalForm`

The fields of a form, checked together when it is sent.

`MinimalForm(…)`

- `required Widget child`: The fields, laid out as the screen likes.
- `VoidCallback? onSubmitted`: Called by `submit` when every field is fine, after each field's `onSaved`.

## `MinimalTextFormField`

A text field that is checked in a MinimalForm.

`MinimalTextFormField(…)`

- `TextEditingController? controller`: The text; null keeps its own, starting at `initialValue`.
- `String? initialValue`: The first text of a field with no `controller`.
- `FocusNode? focusNode`: Its focus, which a failed submit moves here when this field is the first that is wrong; null keeps its own.
- `FormFieldValidator<String>? validator`: Says what is wrong with the text, or null when it is fine.
- `FormFieldSetter<String>? onSaved`: Gets the text when the form submits and every field is fine.
- `ValueChanged<String>? onChanged`: Reports each edit.
- `ValueChanged<String>? onFieldSubmitted`: Reports the text when the keyboard's action is pressed.
- `AutovalidateMode autovalidateMode = AutovalidateMode.disabled`: When the field checks itself before a submit does; after a failed submit the form checks every field as it is edited whatever this says.
- `String? labelText`: What it holds, over the box.
- `String? hintText`: What an empty field says.
- `String? helperText`: A quiet line under the field; the error replaces it.
- `bool required = false`: Whether it must be filled: the asterisk and "required", as `MinimalTextField.required`.
- `Widget? icon`: A glyph at the field's start.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`
- `bool autofocus = false`: Whether it takes focus when it first shows.
- `bool obscureText = false`: Whether it hides what is typed.
- `int maxLines = 1`: Above 1 the field becomes a notes box that grows to this many lines.
- `int? minLines`: Where a notes box rests; unstated it is `maxLines`.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the keyboard capitalises.
- `Iterable<String>? autofillHints`: What the platform may fill it with: an email, a password.
- `List<TextInputFormatter>? inputFormatters`: What the field lets through as it is typed.
- `bool mono = false`: Set the value in Geist Mono with tabular figures.
- `Widget? suffix`: A unit printed at the field's end.
- `bool clearable = false`: Show a clear glyph at the end while the field holds text.

## `MinimalFormSection`

Form rows under a small heading and a line, without a card.

`MinimalFormSection(…)`

- `String? title`: The group label, printed upper-cased in `MinimalThemeData.label`.
- `Widget? footer`: An explanatory line under the rows.
- `required List<Widget> children`: Its rows.

## `MinimalFormRow`

A setting or a form row: a label with its control at the end.

`MinimalFormRow(…)`

- `required Widget label`: What the row sets.
- `Widget? trailing`: What it shows at its end: a value, a switch, a chevron.
- `VoidCallback? onPressed`: Opens the row; null leaves it still.
- `Widget? icon`: A glyph before the label, in the quiet text colour.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `MinimalInputRow`

A text field inside a row of a form.

`MinimalInputRow(…)`

- `required String labelText`: What it edits.
- `TextEditingController? controller`: The text; null keeps its own.
- `String? hintText`: What an empty field says.
- `String? errorText`: What is wrong with it; null when nothing is.
- `FocusNode? focusNode`: Its focus; null keeps its own.
- `ValueChanged<String>? onChanged`: Reports each edit.
- `ValueChanged<String>? onSubmitted`: Reports the text when the keyboard's action is pressed.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether its text is shown but not edited.
- `bool obscureText = false`: Whether it hides what is typed.
- `int maxLines = 1`: The most lines it grows to.
- `bool mono = false`: Set the value in Geist Mono with tabular figures.
- `Widget? icon`: A glyph before the label, the property-row register.
- `bool autofocus = false`

## `MinimalSelectionGroup`

One choice out of a few, as rows with a line between them.

`MinimalSelectionGroup<T>(…)`

- `required T? value`: The checked row's value; null, or a value no row has, checks none.
- `required ValueChanged<T>? onChanged`: Called with the value of the row chosen; null disables every row.
- `required List<MinimalChoiceRow<T>> children`: The rows.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: The side padding of every row's words and check; the rules run the group's whole width.

## `MinimalChoiceRow`

One option of a MinimalSelectionGroup.

`MinimalChoiceRow<T>(…)`

- `required T value`: What choosing it hands the group's `onChanged`; the row is checked when it equals the group's `value`.
- `required Widget title`: What it is.
- `Widget? subtitle`: A line under the title.
- `Widget? leading`: A glyph, a swatch or an avatar before the title.
- `Widget? content`: Replaces the title and subtitle with richer content; the row keeps its padding, its check and its hit target, and `title` stays what a screen reader hears.
- `bool enabled = true`: Whether it can be chosen; the group's null `onChanged` disables every row.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `MinimalPropertyBar`

The properties of a new thing (due, priority, project) as small pills in a row.

`MinimalPropertyBar(…)`

- `required List<MinimalPropertyPill> pills`: The pills, start to end.

## `MinimalPropertyPill`

One property of a MinimalPropertyBar.

`MinimalPropertyPill(…)`

- `required Widget icon`: Its glyph.
- `required String label`: The value when `hasValue`, else the property's name.
- `String? name`: The property the pill edits, announced before a set value.
- `bool hasValue = false`: Whether the property has a value: printed in the text colour (else the name in the muted text colour).
- `bool mono = false`: Print `label` in mono (a time, a date).
- `VoidCallback? onPressed`: Opens its choice; null leaves it still.
- `List<MinimalMenuItem>? items`: The property's choices, opened as a menu anchored to the pill.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `MinimalFilterBar`

The filters over a list in one strip.

`MinimalFilterBar(…)`

- `required List<Widget> children`: The filters, usually `MinimalFilter`s.
- `Widget? trailing`: A control held at the strip's end, outside the scroll.
- `bool divider = true`: Draw the hairline under the strip; off when a table header or another rule already follows.
- `EdgeInsetsDirectional? padding`: The strip's inset, start and end in reading order: the trailing control keeps `EdgeInsetsDirectional.end` on its far side.

## `MinimalMetaRow`

Small facts of one thing on one quiet line.

`MinimalMetaRow(…)`

- `required Widget middle`: The line's flexible part; it ellipsizes.
- `Widget? leading`: What stands before it.
- `double? leadingWidth`: The width of `leading`'s slot, grown with the text scale as the text in it grow: the adornment stands at its start, and a wider one keeps its own width.
- `Widget? trailing`: What stands after it.
- `double spacing = MinimalSpacing.s8`: Space between the slots.

## Its pieces

`MinimalMenuItem(label, …)`

- `String label`: What it says: the text drawn, heard and found by a letter key.
- `Widget? labelWidget`: A widget drawn in `label`'s place (as Flutter's `DropdownMenuEntry.labelWidget`), in the item's type and colour; `label` stays what a screen reader hears and a letter key finds.
- `VoidCallback? onPressed`: What the item performs once the menu has closed; null disables it.
- `Widget? icon`: A glyph before the label.
- `bool selected = false`: The current choice of a menu that picks one: its text in the full text colour at medium weight and a check at the end, the other items muted.
- `bool isDestructiveAction = false`: The destructive register: the label and glyph in the destructive colour.
- `bool startsGroup = false`: Draw a hairline above this item, opening a new group.
- `MenuSerializableShortcut? shortcut`: The keys that perform it elsewhere, printed as key caps at the end in the platform's order and the reader's words (`⌘ D` on a Mac, `Ctrl D` elsewhere; ui_core's `rawShortcutKeys`): a hint, not a binding.
