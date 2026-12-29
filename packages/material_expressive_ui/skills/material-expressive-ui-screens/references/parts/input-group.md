# Input group: `ExpressiveInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`ExpressiveTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`ExpressiveNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`ExpressiveInputGroup(…)`

- `TextEditingController? controller`: The text; one is made when null.
- `FocusNode? focusNode`: The input's focus; one is made when null.
- `String? hintText`: Shown while the input is empty.
- `String? semanticLabel`: Identifies the value and its unit.
- `List<Widget> leading = const <Widget>[]`: Add-ons before the input.
- `List<Widget> trailing = const <Widget>[]`: Fixed kilogram unit beside the editable value.
- `bool enabled = true`: Whether it takes input.
- `bool isError = false`: Whether the value is wrong: the error outline.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `TextInputAction? textInputAction`: The keyboard's action.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Enter.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveInputGroup(
          semanticLabel: 'Parcel weight in kilograms',
          trailing: [ExpressiveInputGroup.text('kg')],
          hintText: 'Weight',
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
