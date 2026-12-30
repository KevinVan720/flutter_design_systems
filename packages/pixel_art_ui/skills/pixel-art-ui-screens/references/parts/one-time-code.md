# One-time code: `PixelOtpField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`PixelPasswordField`](password-field.md) for a secret people keep.
- [`PixelTextField`](text-field.md) for a code whose length can differ.

## How it is made

`PixelOtpField(…)`

- `int length = 6`: How many figures the code has, a well each.
- `RawOtpController? controller`: Holds the figures; the field keeps its own when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called as the code changes.
- `ValueChanged<String>? onCompleted`: Called once every well holds a figure.
- `String? labelText`: The words over the wells.
- `String? helperText`: Help under the wells.
- `String? errorText`: What is wrong with the code, under the wells.
- `bool obscureText = false`: Whether the figures show as blocks.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: Its name for a screen reader when there is no labelText.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelOtpField(
          semanticLabel: 'Verification code',
          length: 4,
          onChanged: (value) => setState(() => digits = value.length),
        ),
        const PixelGapY(6),
        PixelText(
          digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4',
        ),
      ],
    ),
  );
}
```
