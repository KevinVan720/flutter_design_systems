# Input group: `GlossInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`GlossTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`GlossStepper`](number-field.md) for an amount people step up and down.

## How it is made

`GlossInputGroup(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `Widget? label`: Custom label content.
- `String? labelText`: Identifies the value and its unit.
- `Widget? hint`: Custom hint content.
- `String? hintText`: Shown while it is empty.
- `Widget? helper`: Custom helper content.
- `String? helperText`: The help text under it.
- `Widget? error`: Custom error content.
- `String? errorText`: The error text under it.
- `String? prefixText`: Text at the start, such as https://.
- `String? suffixText`: Fixed kilogram unit beside the editable value.
- `Widget? leading`: An icon at the start.
- `Widget? trailing`: A button at the end.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Enter.
- `bool enabled = true`: Whether it can be used.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossInputGroup(
          labelText: 'Parcel weight in kilograms',
          suffixText: 'kg',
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
