# Password field: `ClayPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`ClayOtpField`](one-time-code.md) for a code that is used once.
- [`ClayTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`ClayPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`
- `String? labelText`: The label above the field.
- `Widget? label`: The label above the field, as a widget: a `Text` takes Clay lettering.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: The hint in the empty field, as a widget.
- `String? helperText`: The help text under it.
- `Widget? helper`: Help under the field, as a widget.
- `String? errorText`: The error text under it.
- `Widget? error`: What is wrong, as a widget, in the danger text colour; it replaces the help.
- `ValueChanged<String>? onChanged`: Each change of the password.
- `ValueChanged<String>? onSubmitted`: Enter.
- `bool enabled = true`: Whether it can be used.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What autofill may offer: a password by default; give `AutofillHints.newPassword` where one is made.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayPasswordField(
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
