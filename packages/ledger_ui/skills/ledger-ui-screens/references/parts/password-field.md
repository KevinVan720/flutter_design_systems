# Password field: `LedgerPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`LedgerCodeField`](one-time-code.md) for a code that is used once.
- [`LedgerTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`LedgerPasswordField(…)`

- `String? labelText`: Identifies the password even when the entry is concealed.
- `String? hintText`: The tertiary text colour's text while it is empty.
- `String? helperText`: The note under the rule.
- `String? errorText`: What is wrong, under the rule in the vermilion; it replaces `helperText`.
- `TextEditingController? controller`: The text typed; null: the field's own.
- `FocusNode? focusNode`: The field's focus; null: the field's own.
- `bool isRequired = false`: Whether the label carries the required mark.
- `bool enabled = true`: Whether it takes text; false holds it, and its eye, in the tertiary text colour.
- `bool hideOnBlur = false`: Whether a shown password hides when focus leaves the field.
- `bool autofocus = false`
- `TextInputAction? textInputAction`: The keyboard's action key.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What a password manager fills it with.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key is pressed.
- `FormFieldValidator<String>? validator`: Checks the text when the enclosing `RawForm` (or Flutter's `Form`) validates, as `TextFormField`'s validator does: the text it returns show under the field as its `errorText` would.
- `FormFieldSetter<String>? onSaved`: Given the text when the enclosing form saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});

  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  bool entered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LedgerPasswordField(
          labelText: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
