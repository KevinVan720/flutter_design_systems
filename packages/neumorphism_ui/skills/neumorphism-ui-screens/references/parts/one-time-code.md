# One-time code: `NeumorphicInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`NeumorphicPasswordField`](password-field.md) for a secret people keep.
- [`NeumorphicTextField`](text-field.md) for a code whose length can differ.

## How it is made

`NeumorphicInputOtp(…)`

- `int length = 6`: Number of digits expected.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: Names the single code entry.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: Called when the entered code reaches the requested length.
- `ValueChanged<String>? onSubmitted`: Invoked by the keyboard's completion action, including a partial code.
- `VoidCallback? onEditingComplete`: Form-owned completion and focus traversal.
- `TextInputAction textInputAction = TextInputAction.done`: The keyboard's completion action.
- `TextInputType keyboardType = TextInputType.number`: The keyboard shown for the numeric code.
- `List<TextInputFormatter> inputFormatters = const []`: Additional formatters, applied before the digit and length limits.
- `Iterable<String> autofillHints = const [AutofillHints.oneTimeCode]`: Hints supplied to the platform's autofill service.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscure = false`: Whether the characters are hidden (a PIN): a filled cell shows a dot.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicInputOtp(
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
