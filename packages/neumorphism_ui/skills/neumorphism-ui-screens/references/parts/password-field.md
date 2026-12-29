# Password field: `NeumorphicPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`NeumorphicInputOtp`](one-time-code.md) for a code that is used once.
- [`NeumorphicTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`NeumorphicPasswordField(…)`

- `TextEditingController? controller`: An optional caller-owned controller.
- `String? labelText`: Identifies the password even when the entry is concealed.
- `String? hintText`: Placeholder text.
- `String? helperText`: Supporting text under the field.
- `String? errorText`: Validation text; non-null marks the field invalid.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Receives the text when the keyboard submits it.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `FocusNode? focusNode`: An optional caller-owned focus node.
- `bool autofocus = false`: Whether it asks for focus when first shown.
- `bool enabled = true`: Whether the field takes input.
- `bool newPassword = false`: Whether this is a new password (autofill offers to make one) rather than the current one.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicPasswordField(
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
