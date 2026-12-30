# Checkbox: `RetroDesktopCheckbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`RetroDesktopSwitch`](switch.md) for a setting that changes at once.
- [`RetroDesktopCheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`RetroDesktopCheckbox(…)`

- `required bool? value`: Whether it is checked; null for one that is partly checked.
- `ValueChanged<bool?>? onChanged`: Called with the new value; null disables it.
- `required String semanticLabel`: The name for a screen reader.
- `bool isError = false`: Whether it is shown as wrong.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopCheckbox(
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
    ),
  );
}
```
