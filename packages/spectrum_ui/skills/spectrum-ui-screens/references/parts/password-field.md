# Password field: `SpectrumPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`SpectrumOtpField`](one-time-code.md) for a code that is used once.
- [`SpectrumTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`SpectrumPasswordField(…)`

- `TextEditingController? controller`: The controller of the text. By default the field has its own.
- `FocusNode? focusNode`: The focus node of the field.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint in an empty field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The outline turns red.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key is pressed.
- `TextInputAction? textInputAction`: The action key on a phone's keyboard.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What a password manager may fill in, such as `AutofillHints.newPassword`.
- `bool enabled = true`: Whether the field can be used.
- `bool autofocus = false`: Whether it takes the focus when it appears.
- `bool required = false`: Whether it has to be filled in.
- `bool hideOnBlur = true`: Whether to hide the password again when you leave the field.
- `SpectrumSize? size`: How large it is; its form's size when null, and medium outside one.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumPasswordField(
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
