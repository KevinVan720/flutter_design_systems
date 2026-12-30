# Checkbox: `HologramCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`HologramSwitch`](switch.md) for a setting that changes at once.
- [`HologramCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`HologramCheckbox(…)`

- `required bool? value`: Checked, unchecked, or (when `tristate`) null for mixed.
- `required ValueChanged<bool?>? onChanged`: Called with the next value; null turns it off.
- `bool tristate = false`: Whether null (mixed) is one of its values.
- `Widget? label`: Words beside it; a tap on them toggles it too.
- `bool isError = false`: Whether it is in error: the danger light.
- `String? semanticLabel`: What a screen reader says when there are no label words.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramCheckbox(
          label: const Text('Email receipt'),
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
