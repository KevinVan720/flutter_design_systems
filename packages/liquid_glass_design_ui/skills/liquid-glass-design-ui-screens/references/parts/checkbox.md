# Checkbox: `GlassCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`GlassSwitch`](switch.md) for a setting that changes at once.

## How it is made

`GlassCheckbox(…)`

- `required bool? value`: Checked (true), clear (false) or mixed (null, with `tristate`).
- `required ValueChanged<bool>? onChanged`: Called with the new value when it is tapped: true for a clear or a mixed box, false for a checked one.
- `bool tristate = false`: Whether `value` may be null, drawn mixed.
- `Widget? label`: Its words, after the box (before it, right to left).
- `GlassControlSize size = GlassControlSize.regular`: How large it is drawn.
- `String? semanticLabel`: What a screen reader calls it; its `label`'s words when null.
- `FocusNode? focusNode`: Its focus node, when the caller moves focus itself.
- `bool autofocus = false`: Whether it takes the focus when it is first shown.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassControlSize`: `mini`, `small`, `regular`, `large`

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassCheckbox(
          label: const Text('Email receipt'),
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
