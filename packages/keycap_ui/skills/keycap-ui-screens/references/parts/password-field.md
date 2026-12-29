# Password field: `KeycapPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`KeycapOtpField`](one-time-code.md) for a code that is used once.
- [`KeycapTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`KeycapPasswordField(…)`

- `TextEditingController? controller`: The text; the field keeps its own when null.
- `FocusNode? focusNode`: The field's focus node.
- `RawPasswordController? passwordController`: Whether the text shows; the field keeps its own when null.
- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, in place of `labelText`'s text.
- `Widget? helper`: Help as a widget, in place of `helperText`'s.
- `Widget? error`: What is wrong as a widget, in place of `errorText`'s.
- `String? hintText`: The text in the empty field.
- `Widget? hint`: The hint as a widget, in place of `hintText`'s text.
- `String? helperText`: Help under the field.
- `String? errorText`: What is wrong, under the field.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the reader submits.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What autofill may offer (a new password's hint for a sign-up).
- `bool enabled = true`: Whether the field is on.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapPasswordField(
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
