# Checkbox: `SketchCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`SketchSwitch`](switch.md) for a setting that changes at once.
- [`SketchCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`SketchCheckbox(…)`

- `required bool? value`: Whether it is checked; null for partly checked, with `tristate`.
- `required ValueChanged<bool?>? onChanged`: Called with the new value; null disables it.
- `bool tristate = false`: Whether a press on a checked one sets it to null before it is unchecked.
- `bool isError = false`: Whether it shows an error.
- `Widget? label`: The label beside it, which can be pressed too.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `FocusNode? focusNode`: The focus node; null creates one.

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchCheckbox(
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
