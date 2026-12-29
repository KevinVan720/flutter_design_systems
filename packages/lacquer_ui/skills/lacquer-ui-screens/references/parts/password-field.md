# Password field: `LacquerPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`LacquerOtpField`](one-time-code.md) for a code that is used once.
- [`LacquerTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`LacquerPasswordField(…)`

- `TextEditingController? controller`: Its text; the field makes its own when null.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Text shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it.
- `ValueChanged<String>? onChanged`: Called as the password changes.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action key.
- `FormFieldValidator<String>? validator`: In a `RawForm`: what is wrong with the password, or null.
- `FormFieldSetter<String>? onSaved`: In a `RawForm`: called with the password when the form saves.
- `bool enabled = true`: Whether it takes input.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What autofill may offer: a password by default; give `AutofillHints.newPassword` where one is made.
- `bool hideOnBlur = false`: Whether a shown password hides again when the focus leaves it.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerPasswordField(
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
