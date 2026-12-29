# Password field: `AppliancePasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`ApplianceOtpField`](one-time-code.md) for a code that is used once.
- [`ApplianceTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`AppliancePasswordField(…)`

- `TextEditingController? controller`: The text's controller; one you give is yours to dispose.
- `FocusNode? focusNode`
- `String? labelText`: Identifies the password even when the entry is concealed.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `Widget? label`: The label as a widget, drawn over `labelText`: a `Text` keeps the label's lettering, any other widget is drawn as given.
- `Widget? helper`: The help as a widget, drawn over `helperText`: a `Text` in the help's print, any other widget as given.
- `Widget? error`: The error as a widget, drawn over `errorText` beside the fault lamp; given, the field is in error.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key submits the text.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What the platform's password manager may fill in.
- `bool hideOnBlur = false`: Whether the text hide again when the field loses the focus.
- `bool enabled = true`: Whether the field takes words.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        AppliancePasswordField(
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
