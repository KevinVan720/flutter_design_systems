# Password field: `PolariscopePasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`PolariscopeOtpField`](one-time-code.md) for a code that is used once.
- [`PolariscopeTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`PolariscopePasswordField(…)`

- `TextEditingController? controller`: The text; the field keeps its own when null.
- `FocusNode? focusNode`: Its focus node.
- `String? label`: Its name, above it.
- `String? hintText`: What shows while it is empty.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, under it; puts it in error.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action.
- `bool enabled = true`: Whether it takes input.
- `bool autofocus = false`: Whether it takes focus when it appears.
- `bool hideOnBlur = true`: Whether a shown password hides when focus leaves the field.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What autofill may put in it (`AutofillHints.newPassword` for a new one).

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopePasswordField(
          label: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
