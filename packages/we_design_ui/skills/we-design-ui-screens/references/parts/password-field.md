# Password field: `WePasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`WeOtpField`](one-time-code.md) for a code that is used once.
- [`WeTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`WePasswordField(…)`

- `TextEditingController? controller`: Its text; its own when null.
- `FocusNode? focusNode`: Its focus; its own when null.
- `String? labelText`: Its name, before what is in it.
- `String? hintText`: Words in the empty field.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text on Enter.
- `TextInputAction? textInputAction`: The key at the corner of the on-screen keyboard.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What a password manager may fill in; take `AutofillHints.newPassword` where an account is made.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when the page opens.
- `bool required = false`: Whether it has to be filled in.
- `bool hideOnBlur = true`: Whether the letters are dots again when the field loses the focus.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WePasswordField(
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
