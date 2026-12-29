# Password field: `CivicPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`CivicCodeField`](one-time-code.md) for a code that is used once.
- [`CivicTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`CivicPasswordField(…)`

- `TextEditingController? controller`: The password; the field's own when null, and never disposed when given.
- `FocusNode? focusNode`
- `String? labelText`: Identifies the password even when the entry is concealed.
- `String? helperText`: What a password takes.
- `String? errorText`: What is wrong and how to put it right; null while it is fine.
- `bool isNewPassword = false`: Whether it makes a password rather than asks for one: the platform offers to make and keep one.
- `bool enabled = true`: Whether it takes input.
- `bool autofocus = false`
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Called with the password when the keyboard submits it.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicPasswordField(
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
