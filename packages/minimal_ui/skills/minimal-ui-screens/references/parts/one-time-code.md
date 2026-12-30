# One-time code: `MinimalInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`MinimalPasswordField`](password-field.md) for a secret people keep.
- [`MinimalTextField`](text-field.md) for a code whose length can differ.

## How it is made

`MinimalInputOtp(…)`

- `int length = 6`: Number of digits expected.
- `int? groupSize`: How many boxes a group joins; null: halves for an even `length` of 6 or 8, one group otherwise.
- `String? labelText`: Names the single code entry.
- `String? errorText`: The message under the boxes; also turns their borders to the destructive colour.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: Called once each time the code becomes whole.
- `ValueChanged<String>? onSubmitted`: Called with the code when the keyboard's action key is pressed.
- `List<TextInputFormatter> inputFormatters = const []`: The caller's formatters (upper-casing letters, say), run before the code's own filter and length, which have the last word.
- `Iterable<String> autofillHints = const [AutofillHints.oneTimeCode]`: What autofill may offer; a one-time code by default.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the figures are hidden (a PIN).
- `TextInputType keyboardType = TextInputType.number`: The keyboard the platform shows.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalInputOtp(
          labelText: 'Verification code',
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
