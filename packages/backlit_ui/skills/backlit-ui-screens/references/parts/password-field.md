# Password field: `BacklitPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`BacklitOtpField`](one-time-code.md) for a code that is used once.
- [`BacklitTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`BacklitPasswordField(…)`

- `TextEditingController? controller`: The text; the field keeps its own when null.
- `FocusNode? focusNode`: Its focus node.
- `String? labelText`: Its name, above it.
- `String? hintText`: What shows while it is empty.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, under it; puts it in error.
- `String? semanticLabel`: What a screen reader calls it; `labelText` when null.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What autofill may put in it (`AutofillHints.newPassword` for a new one).
- `bool enabled = true`: Whether it takes input.
- `bool autofocus = false`: Whether it takes focus when it appears.
- `bool required = false`: Whether it has to be filled in.
- `bool hideOnBlur = true`: Whether a shown password hides when focus leaves the field.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitPasswordField(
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
