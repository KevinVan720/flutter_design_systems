# Input group: `SketchInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`SketchTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`SketchNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`SketchInputGroup(…)`

- `TextEditingController? controller`: Controls the text; the field keeps its own when null.
- `FocusNode? focusNode`: Its focus node.
- `String? labelText`: The label above the field.
- `Widget? label`: What the field is, drawn over it in place of `labelText`.
- `String? hintText`: The hint shown while the field is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: Help under it.
- `Widget? helper`: Help under it, in place of `helperText`.
- `String? errorText`: What is wrong, under it.
- `Widget? error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `String? prefixText`: The add-on before the label.
- `String? suffixText`: The add-on after the text.
- `TextInputType? keyboardType`: The keyboard to show.
- `List<TextInputFormatter>? inputFormatters`: Rules for what may be entered.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `bool enabled = true`: Whether it takes input.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchInputGroup(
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
