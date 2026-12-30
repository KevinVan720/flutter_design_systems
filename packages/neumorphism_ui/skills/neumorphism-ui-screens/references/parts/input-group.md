# Input group: `NeumorphicInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`NeumorphicTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`NeumorphicNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`NeumorphicInputGroup(…)`

- `String? labelText`: Identifies the value and its unit.
- `TextEditingController? controller`: The text; null creates a controller.
- `String? hintText`: Shown while it is empty.
- `String? prefix`: The fixed text before what is typed.
- `String? suffix`: Fixed kilogram unit beside the editable value.
- `Widget? leading`: What is at the start, usually an icon.
- `Widget? trailing`: What is at the end, such as a small button.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard's action button is pressed.
- `String? errorText`: The error text under it.
- `String? helperText`: The help text under it.
- `bool enabled = true`: Whether it can be used.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `FocusNode? focusNode`: The focus node; null creates one.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicInputGroup(
          labelText: 'Parcel weight in kilograms',
          suffix: 'kg',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}
```
