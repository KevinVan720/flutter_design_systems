# Checkbox: `LedgerCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`LedgerSwitch`](switch.md) for a setting that changes at once.
- [`LedgerCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`LedgerCheckbox(…)`

- `required bool? value`: Whether a receipt is requested.
- `required ValueChanged<bool?>? onChanged`: Updates the request when the checkbox changes.
- `bool tristate = false`: Whether it passes through a partly-ticked state (null).
- `Widget? label`: Names the choice.
- `String? semanticLabel`: The spoken name, when the text is not it (or there are none).
- `bool isError = false`: Whether what it holds is wrong.
- `FocusNode? focusNode`: The checkbox's focus; never disposed when given.
- `bool autofocus = false`

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerCheckbox(
          label: Text('Email receipt'),
          value: receipt,
          onChanged: (next) => setState(() => receipt = next ?? false),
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
