# Checkbox: `ClayCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`ClaySwitch`](switch.md) for a setting that changes at once.
- [`ClayCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`ClayCheckbox(…)`

- `required bool? value`: Whether it is checked; null is mixed, with tristate.
- `required ValueChanged<bool?>? onChanged`: Called with the next value; null turns it off.
- `bool tristate = false`: Whether a press steps through mixed as well.
- `bool isError = false`: Whether its value is wrong: its clay takes the danger colour.
- `String? semanticLabel`: What a screen reader calls it, when no label beside it says.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayCheckbox(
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
