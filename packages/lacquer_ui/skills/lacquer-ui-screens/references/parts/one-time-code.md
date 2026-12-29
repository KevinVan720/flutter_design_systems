# One-time code: `LacquerOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`LacquerPasswordField`](password-field.md) for a secret people keep.
- [`LacquerTextField`](text-field.md) for a code whose length can differ.

## How it is made

`LacquerOtpField(…)`

- `int length = 6`: How many characters.
- `RawOtpController? controller`: The code, for a caller that reads or sets it.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `ValueChanged<String>? onChanged`: Called as the code changes.
- `ValueChanged<String>? onCompleted`: Called with the whole code once every box is filled.
- `bool enabled = true`: Whether it takes input.
- `bool error = false`: Marks the entered code as invalid.
- `bool obscureText = false`: Whether the characters are hidden.
- `bool autofocus = false`: Requests focus when the control first appears.
- `String? semanticLabel`: Its name to a screen reader; null: "One-time code".

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LacquerOtpField(
          semanticLabel: 'Verification code',
          length: 4,
          onChanged: (value) => setState(() => digits = value.length),
        ),
        const SizedBox(height: 12),
        Text(digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4'),
      ],
    ),
  );
}
```
