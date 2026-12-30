# One-time code: `CivicCodeField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`CivicPasswordField`](password-field.md) for a secret people keep.
- [`CivicTextField`](text-field.md) for a code whose length can differ.

## How it is made

`CivicCodeField(…)`

- `int length = 6`: How many characters the code has.
- `RawOtpController? controller`: The controller of the code; null creates one.
- `FocusNode? focusNode`
- `String? labelText`: Asks for the code.
- `String? helperText`: Says where the code was sent.
- `String? errorText`: Says what is wrong with the code.
- `ValueChanged<String>? onChanged`: Receives the code as it is typed.
- `ValueChanged<String>? onCompleted`: Receives the code once every place is filled.
- `ValueChanged<String>? onSubmitted`: Called with the code when the user presses the button for done on the keyboard.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`
- `bool obscureText = false`: Whether the characters are hidden, as for a PIN.
- `TextInputType keyboardType = TextInputType.number`: The kind of keyboard; numbers unless you set it.
- `List<TextInputFormatter> inputFormatters = const []`: Formats what is typed, such as to make letters large.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:civic_ui/civic_ui.dart';

class EnterCode extends StatefulWidget {
  const EnterCode({super.key});
  @override
  State<EnterCode> createState() => _EnterCodeState();
}

class _EnterCodeState extends State<EnterCode> {
  int digits = 0;

  @override
  Widget build(BuildContext context) => CivicCodeField(
    length: 4,
    labelText: 'Verification code',
    helperText: digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4',
    onChanged: (code) => setState(() => digits = code.length),
  );
}
```
