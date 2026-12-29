# Checkbox: `BacklitCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`BacklitSwitch`](switch.md) for a setting that changes at once.
- [`BacklitCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`BacklitCheckbox(…)`

- `required bool? value`: Whether it is checked; null is mixed, with `tristate`.
- `required ValueChanged<bool?>? onChanged`: Receives the next value; null turns it off.
- `bool tristate = false`: Whether it cycles through mixed.
- `bool isError = false`: Whether it shows an error: a red line round it.
- `Widget? label`: Words beside the box, one target with it.
- `String? semanticLabel`: Names the box for a screen reader when it has no label.
- `FocusNode? focusNode`: Its focus; its own when null.
- `bool autofocus = false`: Whether it takes the focus when the page opens.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitCheckbox(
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
