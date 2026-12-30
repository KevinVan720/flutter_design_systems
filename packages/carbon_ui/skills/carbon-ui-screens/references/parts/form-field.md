# Form field: `CarbonTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`CarbonCheckboxOptions`](checkbox-group.md) for several boxes under one question.
- [`CarbonTooltip`](tooltip.md) for a hint about a button.

## How it is made

`CarbonTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: How the text could go on, given whole, from its first letter.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? leading`: Something at the start, such as an icon.
- `Widget? trailing`: Something at the end: an icon, a short text or a `CarbonIconButton`.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When the `validator` runs by itself; null leaves it to the form.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How text is capitalised while typing.
- `bool obscureText = false`: Whether the text is hidden, as a password is.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The most lines it grows to before it scrolls; null for no limit.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters it takes; the label's line then shows a count, such as "12/100".

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      child: CarbonTextField(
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
