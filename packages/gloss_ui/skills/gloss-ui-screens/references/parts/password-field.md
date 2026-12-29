# Password field: `GlossPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`GlossOtpField`](one-time-code.md) for a code that is used once.
- [`GlossTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`GlossPasswordField(…)`

- `TextEditingController? controller`: The text, when the caller reads or sets them; null: the field keeps its own.
- `FocusNode? focusNode`: The focus, when the caller moves it; null: the field keeps its own.
- `Widget? label`: Custom label content.
- `String? labelText`: Identifies the password even when the entry is concealed.
- `Widget? hint`: Custom hint content.
- `String? hintText`: What the empty field says.
- `Widget? helper`: Custom helper content.
- `String? helperText`: Help under the well.
- `Widget? error`: Custom error content.
- `String? errorText`: What is wrong, under the well.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Enter.
- `bool enabled = true`: Whether it takes input.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What autofill may offer: a password by default; give `AutofillHints.newPassword` where one is made.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossPasswordField(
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
