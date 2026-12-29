# One-time code: `StudioCodeField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`StudioPasswordField`](password-field.md) for a secret people keep.
- [`StudioTextField`](text-field.md) for a code whose length can differ.

## How it is made

`StudioCodeField(…)`

- `int length = 6`: Number of digits expected.
- `RawOtpController? controller`: The code; yours to dispose.
- `FocusNode? focusNode`
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: Called once every window holds a figure.
- `String? labelText`: Names the single code entry.
- `String? semanticLabel`: What a screen reader calls it; `labelText` when null.
- `String? errorText`: What is wrong, under it.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `bool enabled = true`: Whether it takes figures.
- `bool obscureText = false`: Whether its figures are hidden.
- `bool autofocus = false`

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioCodeField(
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
