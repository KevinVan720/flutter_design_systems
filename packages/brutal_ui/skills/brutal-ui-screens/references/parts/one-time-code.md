# One-time code: `BrutalCodeField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`BrutalPasswordField`](password-field.md) for a secret people keep.
- [`BrutalTextField`](text-field.md) for a code whose length can differ.

## How it is made

`BrutalCodeField(…)`

- `int length = 6`: Number of digits expected.
- `RawOtpController? controller`: The code.
- `FocusNode? focusNode`
- `String? labelText`: Names the single code entry.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, under the cells in red.
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: Called once every cell holds a character.
- `bool autofocus = false`
- `bool enabled = true`: Whether it can be used.
- `bool obscureText = false`: Whether the characters are hidden.
- `TextInputAction? textInputAction`: The keyboard's action key; null takes the platform's (done).
- `ValueChanged<String>? onSubmitted`: Called with the code when the action key is pressed.
- `VoidCallback? onEditingComplete`: Called when the action key finishes the edit, in place of the platform's.
- `Widget Function(Widget)? decorate`: Wraps the input in your own semantics in place of the field's name (`BrutalTextField.decorate`).
- `Widget Function(Widget)? failureLine`: Wraps the drawn error line in place of its live region.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalCodeField(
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
