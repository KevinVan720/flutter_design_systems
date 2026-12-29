# Checkbox: `ApplianceCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`ApplianceSwitch`](switch.md) for a setting that changes at once.
- [`ApplianceCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`ApplianceCheckbox(…)`

- `required bool? value`: Whether a receipt is requested.
- `required ValueChanged<bool?>? onChanged`: Updates the request when the checkbox changes.
- `bool tristate = false`: Whether null (mixed) is a state of its own.
- `String? semanticLabel`: Names the choice.
- `FocusNode? focusNode`
- `bool isError = false`: Whether the box is in error: it says it is invalid, and the red lamp by the message says so on the panel, as a text field's does; its rim keeps its moulding.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceCheckbox(
          semanticLabel: 'Email receipt',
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
