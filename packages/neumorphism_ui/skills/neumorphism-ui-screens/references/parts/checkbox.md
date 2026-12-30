# Checkbox: `NeumorphicCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`NeumorphicSwitch`](switch.md) for a setting that changes at once.
- [`NeumorphicCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`NeumorphicCheckbox(…)`

- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required bool? value`: Whether it is checked; null for partly checked, with `tristate`.
- `required String? semanticLabel`: The name for a screen reader; null for a round one in a row that has the name.
- `ValueChanged<bool?>? onChanged`: Called with the new value; null disables it.
- `bool tristate = false`: Whether a press can also set it to null, for partly checked.
- `bool isError = false`: Whether it shows an error.

`NeumorphicCheckbox.round(…)`: A round checkbox, such as for a task that is done. Without `tristate`, `isError`.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicCheckbox(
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
