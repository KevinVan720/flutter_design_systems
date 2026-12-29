# Checkbox: `LacquerCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`LacquerSwitch`](switch.md) for a setting that changes at once.
- [`LacquerCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`LacquerCheckbox(…)`

- `required bool? value`: Checked, unchecked, or (with `tristate`) null: mixed.
- `required ValueChanged<bool?>? onChanged`: Called with the next value; null turns it off.
- `bool tristate = false`: Whether null (mixed) is a value.
- `String? semanticLabel`: Its name, for a screen reader.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool isError = false`: Whether its value is wrong, as Material's `Checkbox.isError`: its bezel turns to the danger lacquer and a screen reader hears it as invalid.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerCheckbox(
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
