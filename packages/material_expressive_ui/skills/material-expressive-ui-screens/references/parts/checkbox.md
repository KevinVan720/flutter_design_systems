# Checkbox: `ExpressiveCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`ExpressiveSwitch`](switch.md) for a setting that changes at once.
- [`ExpressiveCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`ExpressiveCheckbox(…)`

- `required bool? value`: Whether a receipt is requested.
- `ValueChanged<bool>? onChanged`: Updates the request when the checkbox changes.
- `bool tristate = false`: Whether `value` may be null (Compose's `TriStateCheckbox`).
- `bool isError = false`: Whether to draw the error colours.
- `String? semanticLabel`: Names the choice.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveCheckbox.mark(…)`: The box alone, for a row that takes the tap itself (as `ExpressiveCheckboxRow` does): no touch target, no ripple, no focus, only the box at its 24dp with its states' colours. Also takes `bool enabled = true`. Without `onChanged`, `focusNode`, `autofocus`.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveCheckbox(
          semanticLabel: 'Email receipt',
          value: receipt,
          onChanged: (next) => setState(() => receipt = next),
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
