# Checkbox: `Fluent2Checkbox`

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [`Fluent2Switch`](switch.md) for a setting that changes at once.
- [`Fluent2CheckboxGroup`](checkbox-group.md) for several choices under one question.

## How it is made

`Fluent2Checkbox(…)`

- `required bool? value`: Whether a receipt is requested.
- `required ValueChanged<bool>? onChanged`: Updates the request when the checkbox changes.
- `Widget? label`: Names the choice.
- `String? semanticLabel`: The name for a screen reader; `label` when null.
- `Fluent2CheckboxShape shape = Fluent2CheckboxShape.square`: The shape.
- `Fluent2CheckboxSize size = Fluent2CheckboxSize.medium`: The size of the box.
- `Fluent2LabelPosition labelPosition = Fluent2LabelPosition.after`: Whether the label is `Fluent2LabelPosition.before` or `Fluent2LabelPosition.after` the box; the others aren't allowed.
- `bool invalid = false`: Whether it has a red border for an error.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`Fluent2CheckboxShape`: `square`, `circular`

`Fluent2CheckboxSize`: `medium`, `large`

`Fluent2LabelPosition`: `before`, `after`, `above`, `below`

## Request a receipt

Check Email receipt, then clear it. The summary changes to show whether a receipt was requested.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Checkbox(
          label: Text('Email receipt'),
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
