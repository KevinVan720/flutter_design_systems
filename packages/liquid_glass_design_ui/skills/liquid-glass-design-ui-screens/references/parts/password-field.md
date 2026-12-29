# Password field: `GlassPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`GlassOtpField`](one-time-code.md) for a code that is used once.
- [`GlassTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`GlassPasswordField(…)`

- `TextEditingController? controller`: The password; the field keeps its own when null.
- `FocusNode? focusNode`
- `RawPasswordController? passwordController`: Whether the password shows, for an app that shows or hides it itself; the field keeps its own when null.
- `String? hintText`: Words shown while it is empty.
- `GlassTextFieldStyle? fieldStyle`: The grey capsule, AppKit's box, glass or no box; null for the one that suits the device.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`
- `bool hideOnBlur = true`: Whether a password that shows hides again when the field is left.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What the platform's autofill may put in it.
- `ValueChanged<String>? onChanged`: Called on every change of the password.
- `ValueChanged<String>? onSubmitted`: Called by the keyboard's action key.
- `VoidCallback? onEditingComplete`: Called when editing is done.
- `String? semanticLabel`: What a screen reader calls the field.
- `String? errorText`: What was wrong with the password: the field empties and says so under it until a character is typed.
- `Brightness? brightness`: Light or dark; the platform's when null.

## Its pieces

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassPasswordField(
          semanticLabel: 'Sample password',
          hintText: 'Password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
