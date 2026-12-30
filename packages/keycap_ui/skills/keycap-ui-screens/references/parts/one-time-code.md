# One-time code: `KeycapOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`KeycapPasswordField`](password-field.md) for a secret people keep.
- [`KeycapTextField`](text-field.md) for a code whose length can differ.

## How it is made

`KeycapOtpField(…)`

- `int length = 6`: How many characters the code has.
- `RawOtpController? controller`: The code; the field keeps its own when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called as the code changes.
- `ValueChanged<String>? onCompleted`: Called with the whole code once every well is full.
- `String? semanticLabel`: The field's name for a screen reader.
- `bool invalid = false`: Whether the code was wrong: the wells' edges in the danger text colour.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the characters are hidden.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapOtpField(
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
