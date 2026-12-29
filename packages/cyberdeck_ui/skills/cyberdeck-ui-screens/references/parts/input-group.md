# Input group: `CyberdeckInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`CyberdeckTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`CyberdeckNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`CyberdeckInputGroup(…)`

- `Widget? prefix`: Optional leading add-on widget.
- `Widget? suffix`: Optional trailing add-on widget.
- `TextEditingController? controller`: Optional editing controller.
- `FocusNode? focusNode`: Optional focus node.
- `String? labelText`: Optional label above the group.
- `String? hintText`: Hint text inside the input field.
- `String? helperText`: Optional helper copy.
- `String? errorText`: Optional error message.
- `Widget? label`: The label, any widget, in place of `labelText`.
- `Widget? helper`: Help under the group, any widget, in place of `helperText`.
- `Widget? error`: What is wrong, any widget, in place of `errorText`.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `TextInputType? keyboardType`: The keyboard a phone shows for it (`TextInputType.number` for a figure); the text keyboard when null.
- `bool enabled = true`: Whether input is enabled.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class WeighParcel extends StatefulWidget {
  const WeighParcel({super.key});

  @override
  State<WeighParcel> createState() => _WeighParcelState();
}

class _WeighParcelState extends State<WeighParcel> {
  String weight = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CyberdeckInputGroup(
          labelText: 'Parcel weight in kilograms',
          suffix: const Text('kg'),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}
```
