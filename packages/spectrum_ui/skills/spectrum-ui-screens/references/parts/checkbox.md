# Checkbox: `SpectrumCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`SpectrumSwitch`](switch.md) for a setting that changes at once.
- [`SpectrumCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`SpectrumCheckbox(…)`

- `required bool? value`: Whether the box is checked. Null shows a dash, with `tristate`.
- `required ValueChanged<bool?>? onChanged`: Called with the new value. Null disables the box.
- `bool tristate = false`: Whether the box can also be mixed.
- `bool isError = false`: Whether to show an error. The outline turns red.
- `Widget? label`: The text beside the box. Pressing it checks the box as well.
- `SpectrumSize? size`: How large it is; its form's size when null, and medium outside one.
- `bool? emphasized`: Whether it is in the accent while it is on, where it matters more than what is round it; its form's when null.
- `String? semanticLabel`: The name of the box for a screen reader, when there is no label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumCheckbox(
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
