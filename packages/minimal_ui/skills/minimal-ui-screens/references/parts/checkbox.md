# Checkbox: `MinimalCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`MinimalSwitch`](switch.md) for a setting that changes at once.
- [`MinimalCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`MinimalCheckbox(…)`

- `required bool value`: Whether it is checked.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `double size = 16`: Its width and height.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool invalid = false`: Whether its value is wrong: the border is red.
- `bool mixed = false`: Whether it is partly checked, as for "Select all" with some selected.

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
