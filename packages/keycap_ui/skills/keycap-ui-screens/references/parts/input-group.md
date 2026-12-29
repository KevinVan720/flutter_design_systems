# Input group: `KeycapInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`KeycapTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`KeycapStepper`](number-field.md) for an amount people step up and down.

## How it is made

`KeycapInputGroup(…)`

- `TextEditingController? controller`: The text; the field keeps its own when null.
- `FocusNode? focusNode`: The entry's focus node.
- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, in place of `labelText`'s text.
- `Widget? helper`: Help as a widget, in place of `helperText`'s.
- `Widget? error`: What is wrong as a widget, in place of `errorText`'s.
- `String? hintText`: The text in the empty entry.
- `Widget? hint`: The hint as a widget, in place of `hintText`'s text.
- `String? helperText`: Help under the field.
- `String? errorText`: What is wrong, under the field.
- `String? semanticLabel`: The field's name for a screen reader, when there is no `labelText`.
- `String? prefixText`: Text printed before the entry.
- `String? suffixText`: Text printed after it.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the reader submits.
- `TextInputType? keyboardType`: The keyboard to show.
- `List<TextInputFormatter>? inputFormatters`: Rules for what may be entered.
- `bool enabled = true`: Whether the field is on.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapInputGroup(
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
