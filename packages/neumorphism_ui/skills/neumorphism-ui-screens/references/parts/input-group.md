# Input group: `NeumorphicInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`NeumorphicTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`NeumorphicNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`NeumorphicInputGroup(…)`

- `String? labelText`: Identifies the value and its unit.
- `TextEditingController? controller`: An optional caller-owned controller.
- `String? hintText`: Placeholder text.
- `String? prefix`: Text before the value.
- `String? suffix`: Fixed kilogram unit beside the editable value.
- `Widget? leading`: A glyph or small part at the groove's start.
- `Widget? trailing`: An action at the groove's end.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Receives the text when the keyboard submits it.
- `String? errorText`: Validation text; non-null marks the field invalid.
- `String? helperText`: Supporting text under the groove.
- `bool enabled = true`: Whether the field takes input.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `FocusNode? focusNode`: An optional caller-owned focus node.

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
