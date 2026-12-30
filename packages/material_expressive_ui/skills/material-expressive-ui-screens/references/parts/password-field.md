# Password field: `ExpressivePasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`ExpressiveInputOtp`](one-time-code.md) for a code that is used once.
- [`ExpressiveTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`ExpressivePasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: Filled or outlined.
- `String? labelText`: Identifies the password even when the entry is concealed.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool hideOnBlur = false`: Whether the text hides again when the field loses focus.
- `Iterable<String> autofillHints = const <String>[AutofillHints.password]`: What autofill offers.
- `TextInputAction? textInputAction`: The keyboard's action.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Enter.
- `FormFieldValidator<String>? validator`: Checks the password when an enclosing `Form` validates (or as `autovalidateMode` says): the message it returns shows as the error, after `errorText`.
- `FormFieldSetter<String>? onSaved`: Told the password when an enclosing `Form` saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs on its own; on the `Form`'s word only when null.

## Its pieces

`ExpressiveTextFieldKind`: `filled`, `outlined`

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressivePasswordField(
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
