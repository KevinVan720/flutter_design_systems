# Input group: `BrutalInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`BrutalTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`BrutalStepper`](number-field.md) for an amount people step up and down.

## How it is made

`BrutalInputGroup(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`
- `String? labelText`: Identifies the value and its unit.
- `String? hintText`: The text in the empty field.
- `String? helperText`: The help text below the field.
- `String? errorText`: The error text below the field.
- `String? before`: The text before the input.
- `String? after`: Fixed kilogram unit beside the editable value.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter.
- `bool enabled = true`: Whether the field is enabled.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalInputGroup(
          labelText: 'Parcel weight in kilograms',
          after: 'kg',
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
