# Checkbox: `PixelCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`PixelSwitch`](switch.md) for a setting that changes at once.
- [`PixelCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`PixelCheckbox(…)`

- `required bool? value`: Checked, unchecked, or (with tristate) null for mixed.
- `required ValueChanged<bool?>? onChanged`: Called with the next value; null turns the checkbox off.
- `bool tristate = false`: Whether a press passes through mixed.
- `bool isError = false`: Whether it is in error: its edge, or its key, turns the danger colour.
- `String? semanticLabel`: What it checks, for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `Widget? label`: Its words beside the box; the row is then the target, and the words its name.

Used with it: [`PixelGapY`](page.md).

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelCheckbox(
          semanticLabel: 'Email receipt',
          value: receipt,
          onChanged: (next) => setState(() => receipt = next ?? false),
        ),
        const PixelGapY(6),
        Text(
          receipt ? 'Email receipt requested' : 'No email receipt requested',
        ),
      ],
    ),
  );
}
```
