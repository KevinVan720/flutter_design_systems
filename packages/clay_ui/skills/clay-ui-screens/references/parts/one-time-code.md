# One-time code: `ClayOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`ClayPasswordField`](password-field.md) for a secret people keep.
- [`ClayTextField`](text-field.md) for a code whose length can differ.

## How it is made

`ClayOtpField(…)`

- `int length = 6`: How many characters.
- `RawOtpController? controller`: The code, for a caller that reads or sets it.
- `FocusNode? focusNode`
- `ValueChanged<String>? onChanged`: Each change of the code.
- `ValueChanged<String>? onCompleted`: The whole code, once every cup is filled.
- `bool enabled = true`: Whether it can be used.
- `bool isError = false`: Whether the code was wrong: every cup tinted toward the danger colour.
- `bool obscureText = false`: Whether the characters are hidden.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader calls it; null: "One-time code".

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayOtpField(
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
