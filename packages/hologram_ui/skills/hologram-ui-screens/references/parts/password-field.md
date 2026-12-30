# Password field: `HologramPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`HologramOtpField`](one-time-code.md) for a code that is used once.
- [`HologramTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`HologramPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: Its label, over it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it in the danger light.
- `ValueChanged<String>? onChanged`: Called as the words change.
- `ValueChanged<String>? onSubmitted`: Called with the words on the keyboard's action.
- `FormFieldValidator<String>? validator`: Checks the words in a form.
- `FormFieldSetter<String>? onSaved`: Saves the words in a form.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What the platform may fill it with.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramPasswordField(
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
