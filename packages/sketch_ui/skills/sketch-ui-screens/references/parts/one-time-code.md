# One-time code: `SketchOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`SketchPasswordField`](password-field.md) for a secret people keep.
- [`SketchTextField`](text-field.md) for a code whose length can differ.

## How it is made

`SketchOtpField(…)`

- `int length = 6`: How many figures.
- `RawOtpController? controller`: Holds the figures; the field keeps its own when null.
- `FocusNode? focusNode`: Its focus node.
- `ValueChanged<String>? onChanged`: Called as the figures change.
- `ValueChanged<String>? onCompleted`: Called once every box holds a figure.
- `String? errorText`: What is wrong with the code, under the boxes, each drawn in the danger colour; null: nothing.
- `Widget? error`: The error widget to display for an invalid code.
- `bool obscureText = false`: Whether the figures show as dots.
- `bool enabled = true`: Whether it takes input.
- `bool autofocus = false`: Whether it takes focus when it first appears.
- `String? semanticLabel`: What a screen reader calls it; "One-time code" when null.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchOtpField(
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
