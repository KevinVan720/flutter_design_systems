# Checkbox: `KeycapCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`KeycapSwitch`](switch.md) for a setting that changes at once.
- [`KeycapCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`KeycapCheckbox(…)`

- `required bool? value`: Checked, unchecked, or (with tristate) null for mixed.
- `required ValueChanged<bool?>? onChanged`: Called with the next value; null turns the checkbox off.
- `bool tristate = false`: Whether null (mixed) is one of its values.
- `String? semanticLabel`: What it checks, for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool isError = false`: Whether its value is wrong, as Material's `Checkbox.isError`: the key's edge and focus ring in the danger text colour, heard as invalid.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapCheckbox(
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
