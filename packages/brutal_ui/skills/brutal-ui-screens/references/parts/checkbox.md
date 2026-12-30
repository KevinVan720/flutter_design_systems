# Checkbox: `BrutalCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`BrutalSwitch`](switch.md) for a setting that changes at once.
- [`BrutalCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`BrutalCheckbox(…)`

- `required bool value`: Whether it is checked.
- `required ValueChanged<bool?>? onChanged`: Called with the new value; null disables it.
- `String? semanticLabel`: The name for a screen reader, when no label beside it says it.
- `bool isError = false`: Whether it shows an error: with a red border, or with a small red square beside it while it is disabled.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalCheckbox(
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
