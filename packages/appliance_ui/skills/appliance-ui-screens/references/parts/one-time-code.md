# One-time code: `ApplianceOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`AppliancePasswordField`](password-field.md) for a secret people keep.
- [`ApplianceTextField`](text-field.md) for a code whose length can differ.

## How it is made

`ApplianceOtpField(…)`

- `int length = 6`: Number of digits expected.
- `RawOtpController? controller`: The code's controller; one you give is yours to dispose.
- `FocusNode? focusNode`
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: Called with the code once every cell is full.
- `String? semanticLabel`: Names the single code entry.
- `bool isError = false`: Whether the code is wrong: the cells' borders turn red.
- `bool enabled = true`: Whether the field takes a code.
- `bool autofocus = false`
- `bool obscureText = false`: Whether the characters are hidden.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceOtpField(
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
