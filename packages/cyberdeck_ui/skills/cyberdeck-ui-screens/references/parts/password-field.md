# Password field: `CyberdeckPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`CyberdeckOtpField`](one-time-code.md) for a code that is used once.
- [`CyberdeckTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`CyberdeckPasswordField(…)`

- `TextEditingController? controller`: Text controller.
- `RawPasswordController? revealController`: Optional reveal state controller.
- `FocusNode? focusNode`: Optional focus node.
- `String? labelText`: Field label.
- `String? hintText`: Placeholder hint.
- `String? helperText`: Optional helper copy.
- `String? errorText`: Optional validation error message.
- `Widget? label`: A widget above it, in place of `labelText`.
- `Widget? hint`: A widget that is shown while it is empty, in place of `hintText`.
- `Widget? helper`: A widget under it for help, in place of `helperText`.
- `Widget? error`: A widget under it for an error, in place of `errorText`.
- `ValueChanged<String>? onChanged`: Called when text changes.
- `ValueChanged<String>? onSubmitted`: Called when submitted.
- `bool enabled = true`: Whether input is enabled.
- `bool autofocus = false`: Whether to take focus immediately.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckPasswordField(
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
