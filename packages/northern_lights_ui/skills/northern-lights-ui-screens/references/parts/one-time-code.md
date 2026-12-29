# One-time code: `AuroraOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`AuroraPasswordField`](password-field.md) for a secret people keep.
- [`AuroraTextField`](text-field.md) for a code whose length can differ.

## How it is made

`AuroraOtpField(…)`

- `int length = 6`: The number of characters in the code.
- `RawOtpController? controller`: The controller of the code. By default the field has its own.
- `FocusNode? focusNode`: The focus node of the field.
- `ValueChanged<String>? onChanged`: Called with the code as it changes.
- `ValueChanged<String>? onCompleted`: Called with the code when every place is filled.
- `String? labelText`: The label above the field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The outline turns red.
- `String? semanticLabel`: The name of the field, for a screen reader. By default the label.
- `bool obscureText = false`: Whether to hide the characters.
- `bool enabled = true`: Whether the field can be used.
- `bool autofocus = false`: Whether it takes the focus when it appears.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraOtpField(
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
