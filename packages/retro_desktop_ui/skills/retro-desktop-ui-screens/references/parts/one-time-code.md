# One-time code: `RetroDesktopInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`RetroDesktopPasswordField`](password-field.md) for a secret people keep.
- [`RetroDesktopTextField`](text-field.md) for a code whose length can differ.

## How it is made

`RetroDesktopInputOtp(…)`

- `required String labelText`: Names the single code entry.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `int length = 6`: Number of digits expected.
- `TextEditingController? controller`: An optional externally owned controller, which holds the code; the caller disposes it.
- `FocusNode? focusNode`
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onSubmitted`: Called with the code when the keyboard's action key is pressed.
- `String? helperText`: Supporting text shown below the input.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: The validation error, when the value needs attention.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `bool enabled = true`: Whether the part accepts user interaction.
- `bool autofocus = false`: Whether this input requests focus when first mounted.
- `bool obscureText = false`: Whether the characters show as dots (a PIN).
- `TextInputAction textInputAction = TextInputAction.done`: The action offered by the platform keyboard.
- `ValueChanged<String>? onCompleted`: Called with the code each time it becomes whole.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action key is pressed, in place of letting go of the focus.
- `List<TextInputFormatter> inputFormatters = const []`: Run before the code's own filter and length (upper-casing letters, say).
- `Iterable<String> autofillHints = const [AutofillHints.oneTimeCode]`: What autofill may offer; a one-time code by default.

Used with it: [`RetroDesktopSurface`](page.md).

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class EnterCode extends StatefulWidget {
  const EnterCode({super.key});

  @override
  State<EnterCode> createState() => _EnterCodeState();
}

class _EnterCodeState extends State<EnterCode> {
  int digits = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopInputOtp(
            labelText: 'Verification code',
            length: 4,
            onChanged: (value) => setState(() => digits = value.length),
          ),
          const SizedBox(height: 12),
          Text(digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4'),
        ],
      ),
    ),
  );
}
```
