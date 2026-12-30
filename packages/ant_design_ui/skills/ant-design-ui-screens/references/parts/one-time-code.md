# One-time code: `AntOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`AntPassword`](password-field.md) for a secret people keep.
- [`AntInput`](text-field.md) for a code whose length can differ.

## How it is made

`AntOtp(…)`

- `int length = 6`: How many characters the code has.
- `AntOtpController? controller`: Its text; its own when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called with the code so far as it changes.
- `ValueChanged<String>? onCompleted`: Called with the code once it is whole.
- `String? labelText`: Its name, over it.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `String? semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.
- `bool obscureText = false`: Whether dots stand for the characters.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `AntSize? size`: The size on a desktop; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the boxes look on a desktop; when null, as in the form.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntOtp(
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
