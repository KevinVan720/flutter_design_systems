# Form field: `LedgerTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`LedgerCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`LedgerTooltip`](tooltip.md) for a hint about a button.

## How it is made

`LedgerTextField(…)`

- `TextEditingController? controller`: The text; the field's own when null.
- `FocusNode? focusNode`: Its focus; the field's own when null.
- `String? labelText`: Visible name for the entry.
- `String? hintText`: Shown while it is empty, in the tertiary text colour.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `String? helperText`: Instruction displayed beside the entry.
- `String? errorText`: Validation message for a one-letter project name.
- `String? prefix`: Before the text, in the serif: a currency sign, a unit.
- `Widget? trailing`: After the text: a small button (a clear, a reveal).
- `bool isRequired = false`: Whether it must be filled: its label carries a mark, and a screen reader says so.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `bool autofocus = false`
- `TextInputType? keyboardType`: The keyboard the field asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalizes the text.
- `List<TextInputFormatter>? inputFormatters`: Formatters run over the text as they are typed.
- `Iterable<String>? autofillHints`: What the platform's autofill may fill in.
- `int? maxLines = 1`: How many lines it grows to; 1 keeps it to one, null lets it grow.
- `int? minLines`: How many lines it stands at the least.
- `ValueChanged<String>? onChanged`: Called with the text as they are typed.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard submits them; the field gives up the focus.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action key is pressed, in place of the field giving up the focus; see `onSubmitted`.
- `FormFieldValidator<String>? validator`: Checks the text when the enclosing `RawForm` (or Flutter's `Form`) validates, as `TextFormField`'s validator does: the text it returns show under the field as its `errorText` would.
- `FormFieldSetter<String>? onSaved`: Given the text when the enclosing form saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says.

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
