# Input group: `ClayInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`ClayTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`ClayNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`ClayInputGroup(…)`

- `TextEditingController? controller`: The text, when the caller reads or sets them; null: the field keeps its own.
- `FocusNode? focusNode`
- `String? labelText`: The label above the field.
- `Widget? label`: The label above the field, as a widget: a `Text` takes Clay lettering.
- `String? hintText`: What the empty field says.
- `Widget? hint`: The hint in the empty field, as a widget.
- `String? helperText`: Help under the well.
- `Widget? helper`: Help under the field, as a widget.
- `String? errorText`: What is wrong, under the well.
- `Widget? error`: What is wrong, as a widget, in the danger text colour; it replaces the help.
- `String? prefixText`: Words at the well's start, behind a groove (https://).
- `String? suffixText`: Text at the field's end, behind a groove (ml, minutes).
- `Widget? leading`: A glyph at the start, inside the well.
- `Widget? trailing`: A key at the end, inside the well.
- `TextInputType? keyboardType`: The keyboard to show.
- `List<TextInputFormatter>? inputFormatters`: What the text may be.
- `ValueChanged<String>? onChanged`: Each change.
- `ValueChanged<String>? onSubmitted`: Enter.
- `bool enabled = true`: Whether it takes words.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayInputGroup(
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
