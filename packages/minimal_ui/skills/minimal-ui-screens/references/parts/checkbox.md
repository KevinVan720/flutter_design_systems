# Checkbox: `MinimalCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`MinimalSwitch`](switch.md) for a setting that changes at once.
- [`MinimalCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`MinimalCheckbox(…)`

- `required bool value`: Whether a receipt is requested.
- `required ValueChanged<bool>? onChanged`: Updates the request when the checkbox changes.
- `double size = 16`: The square's side; 16 in rows and forms, 20 for a lone agreement.
- `String? semanticLabel`: Names the choice.
- `FocusNode? focusNode`: Its focus node, for a caller that moves focus to it (the first agreement still to tick); null keeps one of its own.
- `bool autofocus = false`
- `bool invalid = false`: Whether its value is wrong (shadcn/ui's `aria-invalid`): its border in the destructive colour, its focus ring too, and heard as invalid.
- `bool mixed = false`: Whether it shows mixed instead of `value`: a dash on the filled square, heard as mixed.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class RequestReceipt extends StatefulWidget {
  const RequestReceipt({super.key});

  @override
  State<RequestReceipt> createState() => _RequestReceiptState();
}

class _RequestReceiptState extends State<RequestReceipt> {
  bool receipt = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MinimalCheckbox(
          semanticLabel: 'Email receipt',
          value: receipt,
          onChanged: (next) => setState(() => receipt = next),
        ),
        const SizedBox(height: 12),
        Text(
          receipt ? 'Email receipt requested' : 'No email receipt requested',
        ),
      ],
    ),
  );
}
```
