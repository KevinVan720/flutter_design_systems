# Input group: `HologramInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`HologramTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`HologramNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`HologramInputGroup(…)`

- `Widget? leading`: What stands before the words: a glyph or a unit.
- `Widget? trailing`: What stands after them: a unit or a key.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: Its label, over it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `ValueChanged<String>? onChanged`: Called as the words change.
- `bool enabled = true`: Whether it can be used.
- `TextDirection? textDirection`: The direction of the words and add-ons, where it is not the page's: left to right for an address in a right-to-left app, as a browser keeps a URL field.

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
