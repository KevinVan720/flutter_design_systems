# Checkbox: `GlossCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`GlossSwitch`](switch.md) for a setting that changes at once.
- [`GlossCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`GlossCheckbox(…)`

- `required bool? value`: Whether a receipt is requested.
- `required ValueChanged<bool?>? onChanged`: Updates the request when the checkbox changes.
- `bool tristate = false`: Whether a press steps through mixed as well.
- `bool isError = false`: Whether its value is in error: the socket's border turns ruby, and a screen reader hears it.
- `String? semanticLabel`: Names the choice.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossCheckbox(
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
