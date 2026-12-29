# One-time code: `CyberdeckOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`CyberdeckPasswordField`](password-field.md) for a secret people keep.
- [`CyberdeckTextField`](text-field.md) for a code whose length can differ.

## How it is made

`CyberdeckOtpField(…)`

- `int length = 6`: Number of character cells.
- `RawOtpController? controller`: Optional OTP controller.
- `FocusNode? focusNode`: Optional focus node.
- `ValueChanged<String>? onChanged`: Called as digits are entered.
- `ValueChanged<String>? onCompleted`: Called when all cells are filled.
- `bool enabled = true`: Whether input is enabled.
- `bool isError = false`: Marks all cells in the error colour.
- `bool obscureText = false`: Hides entered characters with bullets.
- `String? semanticLabel`: Screen-reader label.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckOtpField(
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
