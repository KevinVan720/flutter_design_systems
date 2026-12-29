# Checkbox: `NeumorphicCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`NeumorphicSwitch`](switch.md) for a setting that changes at once.
- [`NeumorphicCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`NeumorphicCheckbox(…)`

- `FocusNode? focusNode`: An optional focus node for the control; it uses its own when null.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `required bool? value`: Whether a receipt is requested.
- `required String? semanticLabel`: Names the choice.
- `ValueChanged<bool?>? onChanged`: Updates the request when the checkbox changes.
- `bool tristate = false`: Whether activation cycles through the mixed state.
- `bool isError = false`: Whether to display the validation-error treatment.

`NeumorphicCheckbox.round(…)`: The round form: a raised button that presses in, with a text colour tick, when checked. Without `tristate`, `isError`.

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
