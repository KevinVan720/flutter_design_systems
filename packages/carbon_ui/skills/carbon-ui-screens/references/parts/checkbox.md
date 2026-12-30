# Checkbox: `CarbonCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`CarbonSwitch`](switch.md) for a setting that changes at once.
- [`CarbonCheckboxOptions`](checkbox-group.md) for several choices under one question.

## How it is made

`CarbonCheckbox(…)`

- `required bool? value`: Whether it is checked; null for partly, with `tristate`.
- `required ValueChanged<bool?>? onChanged`: Called with the new value; null disables it.
- `bool tristate = false`: Whether `value` can be null, for partly checked.
- `bool isError = false`: Whether its value is wrong: the border is red.
- `Widget? label`: The label after it, usually a `Text`.
- `String? semanticLabel`: The name for a screen reader; null uses the label.
- `FocusNode? focusNode`: The focus node; null creates one.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonCheckbox(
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
