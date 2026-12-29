# One-time code: `BacklitOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`BacklitPasswordField`](password-field.md) for a secret people keep.
- [`BacklitTextField`](text-field.md) for a code whose length can differ.

## How it is made

`BacklitOtpField(…)`

- `int length = 6`: How many characters the code has.
- `RawOtpController? controller`: The code, when the caller holds it.
- `FocusNode? focusNode`: Its focus.
- `ValueChanged<String>? onChanged`: Called with the code as it changes.
- `ValueChanged<String>? onCompleted`: Called with the code once every cell holds a character.
- `String? labelText`: The words over it.
- `String? helperText`: Help under it.
- `String? errorText`: An error under it.
- `String? semanticLabel`: What a screen reader calls it; `labelText` when null.
- `bool obscureText = false`: Whether the characters are hidden.
- `bool enabled = true`: Whether it takes a code.
- `bool autofocus = false`: Whether it takes focus when it appears.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BacklitOtpField(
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
