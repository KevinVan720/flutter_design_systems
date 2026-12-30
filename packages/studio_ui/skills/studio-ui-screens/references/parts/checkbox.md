# Checkbox: `StudioCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`StudioSwitch`](switch.md) for a setting that changes at once.
- [`StudioCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`StudioCheckbox(…)`

- `required bool value`: Whether a receipt is requested.
- `required ValueChanged<bool>? onChanged`: Updates the request when the checkbox changes.
- `bool isError = false`: Whether it shows an error.
- `String? semanticLabel`: Names the choice.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `bool mixed = false`: Whether it shows a dash instead of `value`, as for "Select all" when only some are.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioCheckbox(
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
