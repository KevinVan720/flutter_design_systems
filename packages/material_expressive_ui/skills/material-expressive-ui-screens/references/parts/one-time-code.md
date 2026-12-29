# One-time code: `ExpressiveInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`ExpressivePasswordField`](password-field.md) for a secret people keep.
- [`ExpressiveTextField`](text-field.md) for a code whose length can differ.

## How it is made

`ExpressiveInputOtp(…)`

- `int length = 6`: Number of digits expected.
- `TextEditingController? controller`: The code, read and written here (a form's or the form contract's controller); the input keeps its own when null.
- `FocusNode? focusNode`: The focus node; the input makes its own when null.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.outlined`: Outlined cells (the default) or filled ones.
- `bool rounded = false`: Expressive's rounded cells.
- `bool numeric = true`: Whether the code is digits only (the number keyboard).
- `bool obscureText = false`: Whether the characters are shown as dots (a PIN).
- `bool enabled = true`: Whether the input takes input.
- `bool autofocus = false`: Whether the input takes focus when first built.
- `bool isError = false`: Whether the code is wrong, without a message of its own.
- `String? errorText`: What is wrong with the code: shown under the cells (`ExpressiveFieldError`), and puts them in error.
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: Told the code when its last cell is filled.
- `ValueChanged<String>? onSubmitted`: Told the code when the keyboard's action key is pressed.
- `VoidCallback? onEditingComplete`: Called when the action key is pressed; null lets go of the focus, as any one-line input does.
- `TextInputAction textInputAction = TextInputAction.done`: The keyboard's action key.
- `List<TextInputFormatter> inputFormatters = const <TextInputFormatter>[]`: The caller's formatters, run before the code's own filter and length, which have the last word.
- `Iterable<String> autofillHints = const <String>[AutofillHints.oneTimeCode]`: What autofill may offer; a one-time code by default.
- `String? semanticLabel`: Names the single code entry.

## Its pieces

`ExpressiveTextFieldKind`: `filled`, `outlined`

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveInputOtp(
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
