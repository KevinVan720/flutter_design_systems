# Password field: `CarbonPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`CarbonOtpField`](one-time-code.md) for a code that is used once.
- [`CarbonTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`CarbonPasswordField(…)`

- `TextEditingController? controller`: Controls the text; the field keeps its own when null.
- `FocusNode? focusNode`: Its focus node.
- `String? labelText`: The label above the field.
- `Widget? label`: What the field is, drawn over it in place of `labelText`.
- `String? hintText`: The hint shown while the field is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: Help under it.
- `Widget? helper`: Help under it, in place of `helperText`.
- `String? errorText`: What is wrong, under it.
- `Widget? error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the reader submits.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`.
- `bool enabled = true`: Whether it takes input.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What autofill may offer.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonPasswordField(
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
