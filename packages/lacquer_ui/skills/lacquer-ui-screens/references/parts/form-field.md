# Form field: `LacquerTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`LacquerCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`LacquerTooltip`](tooltip.md) for a hint about a button.

## How it is made

`LacquerTextField(…)`

- `TextEditingController? controller`: Its text; the field makes its own when null.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Text shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it; the seal sits at its end.
- `Widget? label`: The label, any widget, in place of `labelText`; a screen reader hears its `Text`'s text.
- `Widget? hint`: Shown while it is empty, any widget, in place of `hintText`.
- `Widget? helper`: Help under it, any widget, in place of `helperText`.
- `Widget? error`: What is wrong under it, any widget, in place of `errorText`; the seal stands at its end.
- `String? semanticLabel`: Its name to a screen reader, when there is no `labelText`.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether its text can be read and copied but not changed.
- `bool obscureText = false`: Whether its text is hidden (a password).
- `bool autofocus = false`: Requests focus when the control first appears.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `Iterable<String>? autofillHints`: What autofill may put in it.
- `List<TextInputFormatter>? inputFormatters`: What its input passes through.
- `ValueChanged<String>? onChanged`: Called as its text change.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action key.
- `VoidCallback? onEditingComplete`: Called when editing ends.
- `FormFieldValidator<String>? validator`: In a `RawForm`: what is wrong with its text, or null.
- `FormFieldSetter<String>? onSaved`: In a `RawForm`: called with its text when the form saves.
- `AutovalidateMode? autovalidateMode`: In a `RawForm`: when it checks itself.
- `int? maxLines = 1`: Its most lines; null grows without end.
- `int? minLines`: Its fewest lines.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, quieter.
- `Widget? leading`: An icon at its start.
- `Widget? trailing`: An icon or a button at its end.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class NameProject extends StatefulWidget {
  const NameProject({super.key});
  @override
  State<NameProject> createState() => _NameProjectState();
}

class _NameProjectState extends State<NameProject> {
  bool tooShort = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: LacquerTextField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}
```
