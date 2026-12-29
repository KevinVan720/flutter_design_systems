# Checkbox: `CyberdeckCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`CyberdeckSwitch`](switch.md) for a setting that changes at once.
- [`CyberdeckCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`CyberdeckCheckbox(…)`

- `required bool? value`: Whether it is checked; null for a mixed value when `tristate`.
- `required ValueChanged<bool?>? onChanged`: Called with the next value; null turns it off.
- `bool tristate = false`: Whether a press passes through a mixed value.
- `bool isError = false`: Whether it is in error: its line in the error colour.
- `String? semanticLabel`: What a screen reader calls it.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read them or hold one on.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckCheckbox(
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
