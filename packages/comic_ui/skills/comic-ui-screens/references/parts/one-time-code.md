# One-time code: `ComicInputOtp`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`ComicPasswordField`](password-field.md) for a secret people keep.
- [`ComicTextField`](text-field.md) for a code whose length can differ.

## How it is made

`ComicInputOtp(…)`

- `required String labelText`: Names the single code entry.
- `int length = 6`: Number of digits expected.
- `TextEditingController? controller`: Holds the digits, when the caller does.
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onSubmitted`: Told the keyboard's done.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction textInputAction = TextInputAction.done`: The keyboard's action key.
- `ValueChanged<String>? onCompleted`: Told once each time every box is filled.
- `VoidCallback? onEditingComplete`: Called when editing is completed.
- `Widget Function(Widget)? decorate`: Wraps the input, for application semantics.
- `Widget Function(Widget)? failureLine`: Wraps the error line.
- `List<TextInputFormatter> inputFormatters = const []`: Filters applied before the digits-only rule.
- `Iterable<String> autofillHints = const [AutofillHints.oneTimeCode]`: What the platform may fill it with.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicInputOtp(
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
