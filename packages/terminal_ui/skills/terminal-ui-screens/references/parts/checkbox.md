# Checkbox: `TermCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`TermSwitch`](switch.md) for a setting that changes at once.
- [`TermCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`TermCheckbox(…)`

- `required bool? value`: Whether a receipt is requested.
- `required ValueChanged<bool?>? onChanged`: Updates the request when the checkbox changes.
- `Widget? label`: Names the choice.
- `String? semanticLabel`: What a screen reader calls it in place of `label`: for a control whose text stands elsewhere on the line, such as a config file's key.
- `bool tristate = false`: Whether null is a value (mixed).
- `bool isError = false`: Whether it shows an error (a required box left empty): a `✗` in the danger colour after it, and its brackets in that text colour while it is enabled.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermCheckbox(
          label: Text('Email receipt'),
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
