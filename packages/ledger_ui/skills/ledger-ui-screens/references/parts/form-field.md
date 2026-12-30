# Form field: `LedgerTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`LedgerCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`LedgerTooltip`](tooltip.md) for a hint about a button.

## How it is made

`LedgerTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: The whole text as it could go on; what is still missing is shown after the caret, in grey.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `String? prefix`: The sign of a currency before the text.
- `Widget? trailing`: A small button at the end, such as one to clear the text.
- `bool isRequired = false`: Whether something must be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `TextCapitalization textCapitalization = TextCapitalization.none`: When the keyboard begins with a capital letter.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `int? maxLines = 1`: The number of lines it grows to; null for no limit.
- `int? minLines`: The least number of lines.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard's action button is pressed.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action button is pressed.
- `FormFieldValidator<String>? validator`: Checks the text in a form and returns an error text, or null when it is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called before the form is sent; null follows the form.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      child: LedgerTextField(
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
