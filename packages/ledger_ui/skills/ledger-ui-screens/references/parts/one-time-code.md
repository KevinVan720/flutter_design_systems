# One-time code: `LedgerCodeField`

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [`LedgerPasswordField`](password-field.md) for a secret people keep.
- [`LedgerTextField`](text-field.md) for a code whose length can differ.

## How it is made

`LedgerCodeField(…)`

- `int length = 6`: Number of digits expected.
- `String? labelText`: Names the single code entry.
- `String? helperText`: The note under the slots.
- `String? errorText`: What is wrong, in the vermilion; it replaces `helperText`.
- `RawOtpController? controller`: The code; null: the field's own.
- `FocusNode? focusNode`: The field's focus; null: the field's own.
- `bool enabled = true`: Whether it takes figures.
- `bool obscureText = false`: Whether each figure is written as a bead.
- `bool autofocus = false`
- `String? semanticLabel`: What a screen reader calls it; null: the `labelText`, else "One-time code".
- `ValueChanged<String>? onChanged`: Receives the whole value after each edit.
- `ValueChanged<String>? onCompleted`: Called with the code when its last slot fills.

## Enter a code

Enter or paste 1234. The feedback changes when all four places are filled. Delete one digit to return to the partial state.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerCodeField(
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
