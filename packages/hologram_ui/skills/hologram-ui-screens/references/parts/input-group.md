# Input group: `HologramInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`HologramTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`HologramNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`HologramInputGroup(…)`

- `Widget? leading`: What is before the text, such as an icon or "https://".
- `Widget? trailing`: What is after the text, such as a unit or a button.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `TextInputType? keyboardType`: The type of keyboard.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `bool enabled = true`: Whether it can be used.
- `TextDirection? textDirection`: The direction of the text and of what is beside it, when it isn't that of the page, as for an address in an app from right to left.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramInputGroup(
          labelText: 'Parcel weight in kilograms',
          trailing: const Text('kg'),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}
```
