# Password field: `TermPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`TermOtpField`](one-time-code.md) for a code that is used once.
- [`TermTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`TermPasswordField(…)`

- `TextEditingController? controller`: Reads the local entry without repeating it in the confirmation.
- `FocusNode? focusNode`
- `String? labelText`: Names the editable secret.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Widget? label`: The label as a widget, in place of `labelText`'s text (see `TermTextField.label`).
- `Widget? hint`: The hint as a widget, in place of `hintText`.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: the field is in error while it is given.
- `ValueChanged<String>? onSubmitted`: Called on Return.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});

  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  final password = TextEditingController();

  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermPasswordField(labelText: 'Sample password', controller: password),
        const SizedBox(height: 12),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: password,
          builder: (context, value, child) => Text(
            value.text.isEmpty ? 'Enter a sample word' : 'Sample entered',
          ),
        ),
      ],
    ),
  );
}
```
