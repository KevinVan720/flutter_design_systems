# Checkbox: `AntCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`AntSwitch`](switch.md) for a setting that changes at once.
- [`AntCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`AntCheckbox(…)`

- `required bool? value`: Whether it is on; null for neither, with `tristate`.
- `required ValueChanged<bool?>? onChanged`: Called with the value a press asks for; null turns it off.
- `bool tristate = false`: Whether null is a value.
- `bool isError = false`: Whether what it says is wrong.
- `Widget? label`: Words beside it, part of what is pressed.
- `String? semanticLabel`: What a screen reader says in place of the words.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntCheckbox(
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
