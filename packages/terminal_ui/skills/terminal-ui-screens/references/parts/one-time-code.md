# One-time code: `TermOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`TermPasswordField`](password-field.md) for a secret people keep.
- [`TermTextField`](text-field.md) for a code whose length can differ.

## How it is made

`TermOtpField(…)`

- `int length = 6`: Number of digits expected.
- `RawOtpController? controller`: The code; one given is the caller's to dispose.
- `FocusNode? focusNode`
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: Called when the last cell fills.
- `bool autofocus = false`
- `bool enabled = true`: Whether it can be used.
- `String? errorText`: What is wrong with the code, said on the line under it after a `✗` in the danger colour, every bracket in that colour while it is given; null: nothing is.
- `bool obscureText = false`: Whether each character is written `*`.
- `String? semanticLabel`: Names the single code entry.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermOtpField(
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
