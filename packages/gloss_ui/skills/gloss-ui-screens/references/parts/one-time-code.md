# One-time code: `GlossOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`GlossPasswordField`](password-field.md) for a secret people keep.
- [`GlossTextField`](text-field.md) for a code whose length can differ.

## How it is made

`GlossOtpField(…)`

- `int length = 6`: Number of digits expected.
- `RawOtpController? controller`: The code, for a caller that reads or sets it.
- `FocusNode? focusNode`: The focus, when the caller moves it; null: the field keeps its own.
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: The whole code, once every socket is filled.
- `bool enabled = true`: Whether it takes input.
- `bool isError = false`: Whether the code was wrong.
- `bool obscureText = false`: Whether the characters are hidden.
- `bool autofocus = false`: Whether it takes the focus when it first shows.
- `String? semanticLabel`: Names the single code entry.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossOtpField(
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
