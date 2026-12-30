# Password field: `MinimalPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`MinimalInputOtp`](one-time-code.md) for a code that is used once.
- [`MinimalTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`MinimalPasswordField(…)`

- `String? labelText`: Identifies the password even when the entry is concealed.
- `Widget? label`: The label as a widget, in `labelText`'s place (as `MinimalTextField.label`).
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (as `MinimalTextField.hint`).
- `String? helperText`: A quiet line under the box (the rules a new password keeps); the `errorText` replaces it.
- `Widget? helper`: The help as a widget, in `helperText`'s place (as `MinimalTextField.helper`).
- `String? errorText`: The message under the box.
- `Widget? error`: The error as a widget, in `errorText`'s place (as `MinimalTextField.error`).
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool hideOnBlur = false`: Whether a shown password hides when focus leaves the field.
- `bool newPassword = false`: A password being made (sign-up, a change): the platform offers a strong one rather than the saved one.
- `TextInputAction? textInputAction`
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action submits it.

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalPasswordField(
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
